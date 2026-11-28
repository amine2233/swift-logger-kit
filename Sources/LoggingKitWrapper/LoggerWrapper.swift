import LoggerKit
import Logging

/// A log message compatible with `swift-log`.
public typealias LoggerWrapperMessage = Logger.Message
/// Log metadata compatible with `swift-log`.
public typealias LoggerWrapperMetadata = Logger.Metadata

public protocol LoggerWrapper: Sendable {
    func debug<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    )

    func info<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    )

    func warning<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    )

    func error<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    )

    func trace<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    )

    func notice<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    )
    func critical<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    )

    func debug(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        label: String,
        file: String,
        function: String,
        line: UInt
    )

    func info(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        label: String,
        file: String,
        function: String,
        line: UInt
    )

    func warning(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        label: String,
        file: String,
        function: String,
        line: UInt
    )

    func error(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        label: String,
        file: String,
        function: String,
        line: UInt
    )

    func trace(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        label: String,
        file: String,
        function: String,
        line: UInt
    )

    func notice(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        label: String,
        file: String,
        function: String,
        line: UInt
    )
    func critical(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        label: String,
        file: String,
        function: String,
        line: UInt
    )
}

extension LoggerWrapper {
    /// Logs a debug-level message on behalf of `type` using source-location defaults.
    public func debug<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata? = nil,
        file: String = #file,
        function: String = #function,
        line: UInt = #line
    ) {
        debug(for: type, message: message(), metadata: metadata(), file: file, function: function, line: line)
    }

    /// Logs an info-level message on behalf of `type` using source-location defaults.
    public func info<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata? = nil,
        file: String = #file,
        function: String = #function,
        line: UInt = #line
    ) {
        info(for: type, message: message(), metadata: metadata(), file: file, function: function, line: line)
    }

    /// Logs a warning-level message on behalf of `type` using source-location defaults.
    public func warning<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata? = nil,
        file: String = #file,
        function: String = #function,
        line: UInt = #line
    ) {
        warning(
            for: type,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    /// Logs an error-level message on behalf of `type` using source-location defaults.
    public func error<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata? = nil,
        file: String = #file,
        function: String = #function,
        line: UInt = #line
    ) {
        error(for: type, message: message(), metadata: metadata(), file: file, function: function, line: line)
    }

    /// Logs a trace-level message on behalf of `type` using source-location defaults.
    public func trace<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata? = nil,
        file: String = #file,
        function: String = #function,
        line: UInt = #line
    ) {
        trace(for: type, message: message(), metadata: metadata(), file: file, function: function, line: line)
    }

    /// Logs a notice-level message on behalf of `type` using source-location defaults.
    public func notice<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata? = nil,
        file: String = #file,
        function: String = #function,
        line: UInt = #line
    ) {
        notice(
            for: type,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    /// Logs a critical-level message on behalf of `type` using source-location defaults.
    public func critical<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata? = nil,
        file: String = #file,
        function: String = #function,
        line: UInt = #line
    ) {
        critical(
            for: type,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    /// Logs a debug-level message using `label` as the logger identifier, with source-location defaults.
    public func debug(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata? = nil,
        label: String = "",
        file: String = #file,
        function: String = #function,
        line: UInt = #line
    ) {
        debug(message(), metadata: metadata(), label: label, file: file, function: function, line: line)
    }

    /// Logs an info-level message using `label` as the logger identifier, with source-location defaults.
    public func info(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata? = nil,
        label: String = "",
        file: String = #file,
        function: String = #function,
        line: UInt = #line
    ) {
        info(message(), metadata: metadata(), label: label, file: file, function: function, line: line)
    }

    /// Logs a warning-level message using `label` as the logger identifier, with source-location defaults.
    public func warning(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata? = nil,
        label: String = "",
        file: String = #file,
        function: String = #function,
        line: UInt = #line
    ) {
        warning(message(), metadata: metadata(), label: label, file: file, function: function, line: line)
    }

    /// Logs an error-level message using `label` as the logger identifier, with source-location defaults.
    public func error(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata? = nil,
        label: String = "",
        file: String = #file,
        function: String = #function,
        line: UInt = #line
    ) {
        error(message(), metadata: metadata(), label: label, file: file, function: function, line: line)
    }

    /// Logs a trace-level message using `label` as the logger identifier, with source-location defaults.
    public func trace(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata? = nil,
        label: String = "",
        file: String = #file,
        function: String = #function,
        line: UInt = #line
    ) {
        trace(message(), metadata: metadata(), label: label, file: file, function: function, line: line)
    }

    /// Logs a notice-level message using `label` as the logger identifier, with source-location defaults.
    public func notice(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata? = nil,
        label: String = "",
        file: String = #file,
        function: String = #function,
        line: UInt = #line
    ) {
        notice(message(), metadata: metadata(), label: label, file: file, function: function, line: line)
    }

    /// Logs a critical-level message using `label` as the logger identifier, with source-location defaults.
    public func critical(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata? = nil,
        label: String = "",
        file: String = #file,
        function: String = #function,
        line: UInt = #line
    ) {
        critical(message(), metadata: metadata(), label: label, file: file, function: function, line: line)
    }
}

struct LoggerWrapperDefault: LoggerWrapper {
    private let appLogger: any AppLogger

    init(appLogger: any AppLogger) {
        self.appLogger = appLogger
    }

    /// Log level type for routing to appropriate logger method
    private enum LogLevelType {
        case debug
        case info
        case warning
        case error
        case trace
        case notice
        case critical
    }

    /// Private helper to handle logging with type-based logger
    private func log<T>(
        level: LogLevelType,
        for type: T.Type,
        message: LoggerWrapperMessage,
        metadata: LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    ) {
        let log = appLogger.logger(for: type)
        switch level {
        case .debug:
            log.debug(message, metadata: metadata, file: file, function: function, line: line)
        case .info:
            log.info(message, metadata: metadata, file: file, function: function, line: line)
        case .warning:
            log.warning(message, metadata: metadata, file: file, function: function, line: line)
        case .error:
            log.error(message, metadata: metadata, file: file, function: function, line: line)
        case .trace:
            log.trace(message, metadata: metadata, file: file, function: function, line: line)
        case .notice:
            log.notice(message, metadata: metadata, file: file, function: function, line: line)
        case .critical:
            log.critical(message, metadata: metadata, file: file, function: function, line: line)
        }
    }

    /// Private helper to handle logging with label-based logger
    private func log(
        level: LogLevelType,
        for label: String,
        message: LoggerWrapperMessage,
        metadata: LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    ) {
        let log = appLogger.logger(for: label)
        switch level {
        case .debug:
            log.debug(message, metadata: metadata, file: file, function: function, line: line)
        case .info:
            log.info(message, metadata: metadata, file: file, function: function, line: line)
        case .warning:
            log.warning(message, metadata: metadata, file: file, function: function, line: line)
        case .error:
            log.error(message, metadata: metadata, file: file, function: function, line: line)
        case .trace:
            log.trace(message, metadata: metadata, file: file, function: function, line: line)
        case .notice:
            log.notice(message, metadata: metadata, file: file, function: function, line: line)
        case .critical:
            log.critical(message, metadata: metadata, file: file, function: function, line: line)
        }
    }

    func debug<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    ) {
        log(
            level: .debug,
            for: type,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    func info<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    ) {
        log(
            level: .info,
            for: type,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    func warning<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    ) {
        log(
            level: .warning,
            for: type,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    func error<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    ) {
        log(
            level: .error,
            for: type,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    func trace<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    ) {
        log(
            level: .trace,
            for: type,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    func notice<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    ) {
        log(
            level: .notice,
            for: type,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    func critical<T>(
        for type: T.Type,
        message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        file: String,
        function: String,
        line: UInt
    ) {
        log(
            level: .critical,
            for: type,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    func debug(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        label: String,
        file: String,
        function: String,
        line: UInt
    ) {
        log(
            level: .debug,
            for: label,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    func info(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        label: String,
        file: String,
        function: String,
        line: UInt
    ) {
        log(
            level: .info,
            for: label,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    func warning(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        label: String,
        file: String,
        function: String,
        line: UInt
    ) {
        log(
            level: .warning,
            for: label,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    func error(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        label: String,
        file: String,
        function: String,
        line: UInt
    ) {
        log(
            level: .error,
            for: label,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    func trace(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        label: String,
        file: String,
        function: String,
        line: UInt
    ) {
        log(
            level: .trace,
            for: label,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    func notice(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        label: String,
        file: String,
        function: String,
        line: UInt
    ) {
        log(
            level: .notice,
            for: label,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }

    func critical(
        _ message: @autoclosure () -> LoggerWrapperMessage,
        metadata: @autoclosure () -> LoggerWrapperMetadata?,
        label: String,
        file: String,
        function: String,
        line: UInt
    ) {
        log(
            level: .critical,
            for: label,
            message: message(),
            metadata: metadata(),
            file: file,
            function: function,
            line: line
        )
    }
}
