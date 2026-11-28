import Foundation
import LoggerKit
import Logging

// MARK: - LoggerDestinationBuilder

/// A result builder for constructing arrays of ``LoggerDestination`` using declarative syntax.
///
/// Use this builder with the DSL-based
/// ``LoggerWrapperFactory/makeLoggerKit(for:file:function:line:destinations:)``
/// method to configure destinations in a clean, readable way:
///
/// ```swift
/// let wrapper = try LoggerWrapperFactory.makeLoggerKit(for: "MyApp") {
///     LoggerFactory.consoleLoggerDestination()
///     LoggerFactory.stderrLoggerDestination(minimumLevel: .warning)
///     try LoggerFactory.fileLoggerDestination(
///         fileURL: logsURL.appendingPathComponent("app.log")
///     )
/// }
/// ```
@resultBuilder
public enum LoggerDestinationBuilder {
    /// Builds multiple component arrays into a flattened array.
    public static func buildBlock(_ components: [any LoggerDestination]...) -> [any LoggerDestination] {
        components.flatMap { $0 }
    }

    /// Flattens an array of destination arrays (for loops).
    public static func buildArray(_ components: [[any LoggerDestination]]) -> [any LoggerDestination] {
        components.flatMap { $0 }
    }

    /// Supports optional destinations (if conditions).
    public static func buildOptional(_ component: [any LoggerDestination]?) -> [any LoggerDestination] {
        component ?? []
    }

    /// Supports either branch of an if-else.
    public static func buildEither(first component: [any LoggerDestination]) -> [any LoggerDestination] {
        component
    }

    /// Supports either branch of an if-else.
    public static func buildEither(second component: [any LoggerDestination]) -> [any LoggerDestination] {
        component
    }

    /// Converts a single destination into an array for variadic support.
    public static func buildExpression(_ expression: any LoggerDestination) -> [any LoggerDestination] {
        [expression]
    }

    /// Flattens nested arrays of destinations.
    public static func buildExpression(_ expression: [any LoggerDestination]) -> [any LoggerDestination] {
        expression
    }

    /// Final transformation of the built destinations.
    public static func buildFinalResult(_ component: [any LoggerDestination]) -> [any LoggerDestination] {
        component
    }
}
