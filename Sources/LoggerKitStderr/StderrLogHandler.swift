import Foundation
import LoggerKit
import Logging

// MARK: - LoggerDestinationStderr

/// A log destination that writes formatted entries to standard error.
///
/// Uses `FileHandle.standardError` — available on Darwin and Linux without a C shim.
///
/// ```swift
/// let dest = LoggerFactory.stderrLoggerDestination()
/// ```
final class LoggerDestinationStderr: LoggerDestination, @unchecked Sendable {
    let id: String
    let minimumLevel: LogLevel
    let rules: [any LogRule]
    let formatter: any LogFormatter

    init(
        id: String = "console.stderr",
        minimumLevel: LogLevel = .warning,
        rules: [any LogRule] = [],
        formatter: any LogFormatter = LoggerFactory.defaultLogFormatter(colorize: false)
    ) {
        self.id = id
        self.minimumLevel = minimumLevel
        self.rules = rules
        self.formatter = formatter
    }

    func log(_ entry: LogEntry) {
        guard shouldLog(entry) else { return }

        let line = formatter.format(entry) + "\n"
        guard let data = line.data(using: .utf8) else { return }

        FileHandle.standardError.write(data)
    }
}

// MARK: - Factory

extension LoggerFactory {
    /// Creates a destination that writes formatted entries to standard error.
    ///
    /// On Darwin, LoggerKit already provides stderrLoggerDestination().
    /// This extension adds it on Linux where the Darwin-only implementation is unavailable.
    ///
    /// - Parameters:
    ///   - id: Unique identifier for this destination. Defaults to `"console.stderr"`.
    ///   - minimumLevel: Entries below this level are dropped. Defaults to `.warning`.
    ///   - rules: Additional filtering rules evaluated in order.
    ///   - formatter: Formatter used to render each entry. Defaults to plain (no color).
    public static func stderrLoggerDestination(
        id: String = "console.stderr",
        minimumLevel: LogLevel = .warning,
        rules: [any LogRule] = [],
        formatter: any LogFormatter = LoggerFactory.defaultLogFormatter(colorize: false)
    ) -> any LoggerDestination {
        LoggerDestinationStderr(
            id: id,
            minimumLevel: minimumLevel,
            rules: rules,
            formatter: formatter
        )
    }
}
