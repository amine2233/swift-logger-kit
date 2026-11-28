import CSyslog
import LoggerKit
import Logging

// MARK: - LoggerDestinationSyslog

/// A log destination that writes entries to the system syslog daemon.
///
/// Register it via the factory:
/// ```swift
/// let dest = LoggerFactory.syslogLoggerDestination()
/// ```
final class LoggerDestinationSyslog: LoggerDestination, @unchecked Sendable {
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
            syslog_helper(priority, ptr)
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

// MARK: - Factory

extension LoggerFactory {
    /// Creates a destination that writes to the system syslog daemon.
    ///
    /// - Parameters:
    ///   - id: Unique identifier for this destination. Defaults to `"syslog"`.
    ///   - minimumLevel: Entries below this level are dropped. Defaults to `.info`.
    ///   - rules: Additional filtering rules evaluated in order.
    public static func syslogLoggerDestination(
        id: String = "syslog",
        minimumLevel: LogLevel = .info,
        rules: [any LogRule] = []
    ) -> any LoggerDestination {
        LoggerDestinationSyslog(id: id, minimumLevel: minimumLevel, rules: rules)
    }
}
