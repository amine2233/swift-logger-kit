import Foundation
import Logging

// MARK: - Log Level

/// Maps to swift-log's Logger.Level
public typealias LogLevel = Logger.Level

// MARK: - LogEntry

/// A structured log entry passed to destinations
public struct LogEntry: Sendable {
    public let level: LogLevel
    public let message: String
    public let label: String
    public let metadata: Logger.Metadata?
    public let source: String
    public let file: String
    public let function: String
    public let line: UInt
    public let timestamp: Date

    public init(
        level: LogLevel,
        message: String,
        label: String,
        metadata: Logger.Metadata? = nil,
        source: String = "",
        file: String = #file,
        function: String = #function,
        line: UInt = #line,
        timestamp: Date = Date()
    ) {
        self.level = level
        self.message = message
        self.label = label
        self.metadata = metadata
        self.source = source
        self.file = file
        self.function = function
        self.line = line
        self.timestamp = timestamp
    }
}

// MARK: - LogRule Protocol

/// A composable filter that decides whether an entry should be forwarded to a destination.
/// Rules are evaluated in order; the first `.deny` wins. If all rules return `.allow`, the entry is logged.
public protocol LogRule: Sendable {
    func evaluate(_ entry: LogEntry) -> LogRuleResult
}

public enum LogRuleResult: Sendable {
    case allow
    case deny
}

// MARK: - Built-in Rules

/// Blocks verbose levels (trace & debug) so they only reach file/syslog destinations, not the console.
///
/// ```swift
/// let console = ConsoleDestination()
/// console.rules.append(NoVerboseRule())   // trace + debug are silent on console
///
/// let file = try FileDestination(fileURL: logsURL)
/// // file has no NoVerboseRule → captures everything
/// ```
package struct LogRuleNoVerbose: LogRule {
    package func evaluate(_ entry: LogEntry) -> LogRuleResult {
        switch entry.level {
        case .trace, .debug: .deny
        default: .allow
        }
    }
}

/// Only allows entries whose level falls inside a closed range.
///
/// ```swift
/// console.rules.append(LevelRangeRule(.info ... .warning))
/// ```
package struct LogRuleLevel: LogRule {
    let range: ClosedRange<LogLevel>
    package init(_ range: ClosedRange<LogLevel>) {
        self.range = range
    }

    package func evaluate(_ entry: LogEntry) -> LogRuleResult {
        range.contains(entry.level) ? .allow : .deny
    }
}

/// Only allows entries whose label satisfies the given predicate.
///
/// ```swift
/// fileDestination.rules.append(LabelRule { $0.hasPrefix("Payment") })
/// ```
package struct LogRuleLabel: LogRule {
    let predicate: @Sendable (String) -> Bool
    package init(_ predicate: @escaping @Sendable (String) -> Bool) {
        self.predicate = predicate
    }

    package func evaluate(_ entry: LogEntry) -> LogRuleResult {
        predicate(entry.label) ? .allow : .deny
    }
}

// MARK: - LoggerDestination Protocol

/// Implement this protocol to create a custom log destination (console, file, remote, mock…)
public protocol LoggerDestination: Sendable {
    /// Unique identifier for this destination
    var id: String { get }

    /// Minimum level this destination accepts. Messages below this level are silently dropped.
    var minimumLevel: LogLevel { get }

    /// Additional rules evaluated after the level check. First `.deny` drops the entry.
    var rules: [any LogRule] { get }

    /// Called for every entry that passes all filters
    func log(_ entry: LogEntry)
}

// MARK: - Default filtering helpers

extension LoggerDestination {
    /// Returns `true` when the entry passes the level threshold AND every rule.
    public func shouldLog(_ entry: LogEntry) -> Bool {
        guard entry.level >= minimumLevel else { return false }

        return rules.allSatisfy { $0.evaluate(entry) == .allow }
    }
}
