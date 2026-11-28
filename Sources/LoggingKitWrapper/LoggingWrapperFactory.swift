import Foundation
import LoggerKit
import LoggerKitStderr
import LoggerKitSyslog
import Logging

/// Factory for creating pre-configured ``LoggerWrapper`` instances.
public enum LoggerWrapperFactory: Sendable {
    /// Creates a ``LoggerWrapper`` pre-configured for CLI applications.
    ///
    /// Registers a console destination, a stderr destination for warnings and above,
    /// and two file destinations in the current working directory.
    ///
    /// - Parameters:
    ///   - label: Logger label used to identify the application subsystem.
    ///   - verbose: When `true`, debug and trace messages are included. Defaults to `false`.
    ///   - file: Source file (auto-filled).
    ///   - function: Calling function (auto-filled).
    ///   - line: Source line (auto-filled).
    public static func makeLoggerKitForCLI(
        for label: String,
        verbose: Bool = false,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) throws -> any LoggerWrapper {
        let logsDir = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)

        var rules: [LogRule] = []
        if !verbose {
            rules.append(LoggerFactory.noVerboseLogRule())
        }

        return try makeLoggerKit(
            for: label,
            file: file,
            function: function,
            line: line
        ) {
            LoggerFactory.consoleLoggerDestination(
                minimumLevel: .debug,
                rules: rules
            )
            LoggerFactory.stderrLoggerDestination(
                minimumLevel: .warning
            )
            try LoggerFactory.fileLoggerDestination(
                fileURL: logsDir.appendingPathComponent("app-\(label).log")
            )
            try LoggerFactory.fileLoggerDestination(
                fileURL: logsDir.appendingPathComponent("app.log"),
                fileOverride: false
            )
            try LoggerFactory.fileLoggerDestination(
                fileURL: logsDir.appendingPathComponent("app.log"),
                fileOverride: false
            )
        }
    }

    /// Creates a ``LoggerWrapper`` with a custom set of destinations.
    ///
    /// Registers all provided destinations with ``AppLoggerDefault`` and bootstraps
    /// the logging system if not already started.
    ///
    /// - Parameters:
    ///   - label: Logger label used to identify the application subsystem.
    ///   - destinations: Log destinations to register.
    ///   - file: Source file (auto-filled).
    ///   - function: Calling function (auto-filled).
    ///   - line: Source line (auto-filled).
    public static func makeLoggerKit(
        for label: String,
        destinations: [any LoggerDestination],
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) throws -> any LoggerWrapper {
        // App startup
        destinations.forEach {
            AppLoggerDefault.shared.addDestination($0)
        }
        AppLoggerDefault.shared.bootstrap() // hooks into LoggingSystem once

        // Anywhere
        let log = AppLoggerDefault.shared.logger(for: label)
        log.debug(
            "Starting logger",
            metadata: ["cli": "executor"],
            file: file,
            function: function,
            line: line
        )

        return LoggerWrapperDefault(appLogger: AppLoggerDefault.shared)
    }

    /// Creates a ``LoggerWrapper`` using a DSL builder for destinations.
    ///
    /// Provides a clean, declarative syntax for configuring log destinations
    /// :
    /// You should create a one loger by app
    ///
    /// ```swift
    /// let wrapper = try LoggerWrapperFactory.makeLoggerKit(for: "MyApp") {
    ///     LoggerFactory.consoleLoggerDestination()
    ///     LoggerFactory.stderrLoggerDestination(minimumLevel: .warning)
    ///
    ///     if verbose {
    ///         try LoggerFactory.fileLoggerDestination(
    ///             fileURL: logsURL.appendingPathComponent("debug.log")
    ///         )
    ///     }
    ///
    ///     try LoggerFactory.fileLoggerDestination(
    ///         fileURL: logsURL.appendingPathComponent("app.log")
    ///     )
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - label: Logger label used to identify the application subsystem.
    ///   - file: Source file (auto-filled).
    ///   - function: Calling function (auto-filled).
    ///   - line: Source line (auto-filled).
    ///   - destinations: A closure that builds destinations using ``LoggerDestinationBuilder``.
    public static func makeLoggerKit(
        for label: String,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line,
        @LoggerDestinationBuilder destinations: () throws -> [any LoggerDestination]
    ) throws -> any LoggerWrapper {
        let builtDestinations = try destinations()
        return try makeLoggerKit(
            for: label,
            destinations: builtDestinations,
            file: file,
            function: function,
            line: line
        )
    }
}
