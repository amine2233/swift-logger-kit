import Foundation
import Logging

/// Factory for creating log destinations, formatters, and rules.
public enum LoggerFactory {
    /// The default log formatter (colorized).
    public static var `default`: any LogFormatter {
        defaultLogFormatter()
    }

    /// Creates a log formatter.
    ///
    /// - Parameter colorize: Whether to wrap level badges in ANSI color codes. Defaults to `true`.
    public static func defaultLogFormatter(colorize: Bool = true) -> any LogFormatter {
        LogFormatterDefault(colorize: colorize)
    }

    /// Creates a destination that writes to stdout.
    ///
    /// - Parameters:
    ///   - id: Unique identifier for this destination.
    ///   - minimumLevel: Entries below this level are dropped.
    ///   - rules: Additional filtering rules evaluated in order.
    ///   - formatter: Formatter used to render each entry.
    public static func consoleLoggerDestination(
        id: String = "console.stdout",
        minimumLevel: LogLevel = .debug,
        rules: [any LogRule] = [],
        formatter: any LogFormatter = LoggerFactory.default
    ) -> any LoggerDestination {
        LoggerDestinationConsole(
            id: id,
            minimumLevel: minimumLevel,
            rules: rules,
            formatter: formatter
        )
    }

#if canImport(Darwin)
    /// Creates a destination that writes to stderr (Darwin only).
    ///
    /// - Parameters:
    ///   - id: Unique identifier for this destination.
    ///   - minimumLevel: Entries below this level are dropped.
    ///   - rules: Additional filtering rules evaluated in order.
    ///   - formatter: Formatter used to render each entry.
    public static func darwinStderrLoggerDestination(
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

    /// Creates a destination that writes to syslog (Darwin only).
    ///
    /// - Parameters:
    ///   - id: Unique identifier for this destination.
    ///   - minimumLevel: Entries below this level are dropped.
    ///   - rules: Additional filtering rules evaluated in order.
    ///   - formatter: Formatter used to render each entry.
    public static func darwinSyslogLoggerDestination(
        id: String = "console.stderr",
        minimumLevel: LogLevel = .warning,
        rules: [any LogRule] = []
    ) -> any LoggerDestination {
        LoggerDestinationSyslogDarwin(
            id: id,
            minimumLevel: minimumLevel,
            rules: rules
        )
    }
#endif

    /// Creates a destination that appends entries to a file.
    ///
    /// - Parameters:
    ///   - id: Unique identifier for this destination.
    ///   - fileURL: Path to the log file.
    ///   - minimumLevel: Entries below this level are dropped.
    ///   - rules: Additional filtering rules evaluated in order.
    ///   - formatter: Formatter used to render each entry.
    ///   - fileManager: File manager used to create the file.
    ///   - override: When `true` the file is recreated empty on init; when `false` new entries are appended.
    public static func fileLoggerDestination(
        id: String = "file",
        fileURL: URL,
        minimumLevel: LogLevel = .debug,
        rules: [any LogRule] = [],
        formatter: any LogFormatter = LoggerFactory.defaultLogFormatter(colorize: false),
        fileManager: FileManager = .default,
        fileOverride override: Bool = true
    ) throws -> any LoggerDestination {
        try LoggerDestinationFile(
            id: id,
            fileURL: fileURL,
            minimumLevel: minimumLevel,
            rules: rules,
            formatter: formatter,
            fileManager: fileManager,
            override: override
        )
    }

    /// Creates a rule that blocks `trace` and `debug` entries.
    public static func noVerboseLogRule() -> any LogRule {
        LogRuleNoVerbose()
    }

    /// Creates a rule that only allows entries whose level falls inside `range`.
    ///
    /// - Parameter range: The inclusive level range to allow.
    public static func levelLogRule(
        _ range: ClosedRange<LogLevel>
    ) -> any LogRule {
        LogRuleLevel(range)
    }

    /// Creates a rule that only allows entries whose label satisfies `predicate`.
    ///
    /// - Parameter predicate: A closure that returns `true` for labels that should be logged.
    public static func labelLogRule(
        _ predicate: @escaping @Sendable (String) -> Bool
    ) -> any LogRule {
        LogRuleLabel(predicate)
    }
}
