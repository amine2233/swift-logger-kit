import Foundation
import Logging

#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

// MARK: - ANSI Colors

/// ANSI escape code helpers for terminal colorization.
public enum ANSIColor: String {
    case reset = "\u{001B}[0m"
    // Standard
    case black = "\u{001B}[30m"
    case red = "\u{001B}[31m"
    case green = "\u{001B}[32m"
    case yellow = "\u{001B}[33m"
    case blue = "\u{001B}[34m"
    case magenta = "\u{001B}[35m"
    case cyan = "\u{001B}[36m"
    case white = "\u{001B}[37m"
    // Bright
    case brightRed = "\u{001B}[91m"
    case brightYellow = "\u{001B}[93m"
    case brightBlue = "\u{001B}[94m"
    case brightMagenta = "\u{001B}[95m"
    case brightCyan = "\u{001B}[96m"
    case brightWhite = "\u{001B}[97m"

    /// Wrap a string with this color and auto-reset.
    public func apply(to string: String) -> String {
        "\(rawValue)\(string)\(ANSIColor.reset.rawValue)"
    }
}

extension LogLevel {
    /// Default ANSI color associated with each log level.
    public var ansiColor: ANSIColor {
        switch self {
        case .trace: .white
        case .debug: .cyan
        case .info: .blue
        case .notice: .brightCyan
        case .warning: .yellow
        case .error: .red
        case .critical: .brightRed
        }
    }
}

// MARK: - Formatter

public protocol LogFormatter: Sendable {
    func format(_ entry: LogEntry) -> String
}

struct LogFormatterDefault: LogFormatter {
    var colorize: Bool

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        return formatter
    }()

    init(colorize: Bool = true) {
        self.colorize = colorize
    }

    func format(_ entry: LogEntry) -> String {
        let timestamp = LogFormatterDefault.dateFormatter.string(from: entry.timestamp)
        let file = URL(fileURLWithPath: entry.file).lastPathComponent

        let levelBadge: String = {
            let raw = entry.level.rawValue.uppercased()
            return colorize ? entry.level.ansiColor.apply(to: raw) : raw
        }()

        var base = "\(timestamp) [\(levelBadge)] [\(entry.label)] \(entry.message)  (\(file):\(entry.line))"
        if let meta = entry.metadata, !meta.isEmpty {
            base += " | \(meta)"
        }
        return base
    }
}

// MARK: - ConsoleDestination (stdout)

final class LoggerDestinationConsole: LoggerDestination, @unchecked Sendable {
    let id: String
    let minimumLevel: LogLevel
    let rules: [any LogRule]
    let formatter: any LogFormatter

    init(
        id: String,
        minimumLevel: LogLevel,
        rules: [any LogRule],
        formatter: any LogFormatter
    ) {
        self.id = id
        self.minimumLevel = minimumLevel
        self.rules = rules
        self.formatter = formatter
    }

    func log(_ entry: LogEntry) {
        guard shouldLog(entry) else { return }

        print(formatter.format(entry))
    }
}

// MARK: - StderrDestination

#if canImport(Darwin)
final class LoggerDestinationStderr: LoggerDestination, Sendable {
#if canImport(Glibc)
    struct StdioWriter {
        func write(_ message: String) {
            message.withCString { ptr in
                _ = fputs(ptr, Glibc.stdout)
            }
        }

        func error(_ message: String) {
            message.withCString { ptr in
                _ = fputs(ptr, Glibc.stderr)
            }
        }
    }
#else
    struct StdioWriter {
        func write(_ message: String) {
            message.withCString { cstr in
                _ = fputs(cstr, Darwin.stdout)
            }
        }

        func error(_ message: String) {
            message.withCString { ptr in
                _ = fputs(ptr, Darwin.stderr)
            }
        }
    }
#endif

    private let stdioWriter = StdioWriter()
    let id: String
    let minimumLevel: LogLevel
    let rules: [any LogRule]
    let formatter: any LogFormatter

    init(
        id: String,
        minimumLevel: LogLevel,
        rules: [any LogRule],
        formatter: any LogFormatter
    ) {
        self.id = id
        self.minimumLevel = minimumLevel
        self.rules = rules
        self.formatter = formatter
    }

    func log(_ entry: LogEntry) {
        guard shouldLog(entry) else { return }

        let line = formatter.format(entry) + "\n"
        stdioWriter.write(line)
    }
}
#endif

// MARK: - FileDestination

final class LoggerDestinationFile: LoggerDestination, @unchecked Sendable {
    let id: String
    let minimumLevel: LogLevel
    let rules: [any LogRule]
    var formatter: any LogFormatter

    private let fileURL: URL
    private let queue = DispatchQueue(label: "swiftlogger.file", qos: .utility)
    private var fileHandle: FileHandle?

    init(
        id: String,
        fileURL: URL,
        minimumLevel: LogLevel,
        rules: [any LogRule],
        formatter: any LogFormatter,
        fileManager: FileManagerLogger,
        override: Bool = true
    ) throws {
        self.id = id
        self.fileURL = fileURL
        self.minimumLevel = minimumLevel
        self.rules = rules
        self.formatter = formatter

        if override || !fileManager.fileExists(atPath: fileURL.path) {
            fileManager.createFile(atPath: fileURL.path, contents: nil, attributes: nil)
        }
        self.fileHandle = try FileHandle(forWritingTo: fileURL)
        fileHandle?.seekToEndOfFile()
    }

    deinit {
        try? fileHandle?.close()
    }

    func log(_ entry: LogEntry) {
        guard shouldLog(entry) else { return }

        let line = formatter.format(entry) + "\n"
        guard let data = line.data(using: .utf8) else { return }

        queue.async { [weak self] in
            self?.fileHandle?.write(data)
        }
    }

    /// Blocks until all pending file-write operations have completed.
    func flush() {
        queue.sync {}
    }
}

// MARK: - SyslogDestination (Apple/Linux only)

#if canImport(Darwin)
import struct Foundation.Data

final class LoggerDestinationSyslogDarwin: LoggerDestination, @unchecked Sendable {
    let id: String
    let minimumLevel: LogLevel
    let rules: [any LogRule]

    init(
        id: String = "syslog",
        minimumLevel: LogLevel = .info,
        rules: [any LogRule] = []
    ) {
        self.id = id
        self.minimumLevel = minimumLevel
        self.rules = rules
        openlog(nil, LOG_PID | LOG_CONS, LOG_USER)
    }

    deinit {
        closelog()
    }

    func log(_ entry: LogEntry) {
        guard shouldLog(entry) else { return }

        let priority = syslogPriority(for: entry.level)
        let message = "[\(entry.label)] \(entry.message)"
        message.withCString { ptr in
            vsyslog(priority, ptr, getVaList([]))
        }
    }

    private func syslogPriority(for level: LogLevel) -> Int32 {
        switch level {
        case .trace: LOG_DEBUG
        case .debug: LOG_DEBUG
        case .info: LOG_INFO
        case .notice: LOG_NOTICE
        case .warning: LOG_WARNING
        case .error: LOG_ERR
        case .critical: LOG_CRIT
        }
    }
}
#endif
