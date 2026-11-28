import Foundation
import Logging

// MARK: - MultiplexLogHandler

/// A `LogHandler` that fans out every log message to registered `LoggerDestination`s.
/// Register it once with `LoggingSystem.bootstrap` or use `AppLogger` for a higher-level API.
struct LogHandlerMultiplex: LogHandler {
    // MARK: Properties

    private let label: String
    private let destinations: [any LoggerDestination]

    // LogHandler required conformance
    var logLevel: Logger.Level = .trace
    var metadata: Logger.Metadata = [:]

    // MARK: Init

    init(label: String, destinations: [any LoggerDestination]) {
        self.label = label
        self.destinations = destinations
    }

    // MARK: LogHandler

    subscript(metadataKey key: String) -> Logger.Metadata.Value? {
        get { metadata[key] }
        set { metadata[key] = newValue }
    }

    // swiftlint:disable:next function_parameter_count
    func log(
        level: Logger.Level,
        message: Logger.Message,
        metadata: Logger.Metadata?,
        source: String,
        file: String,
        function: String,
        line: UInt
    ) {
        // Merge handler metadata with call-site metadata
        var merged = self.metadata
        if let extra = metadata {
            merged.merge(extra) { _, new in new }
        }

        let entry = LogEntry(
            level: level,
            message: message.description,
            label: label,
            metadata: merged.isEmpty ? nil : merged,
            source: source,
            file: file,
            function: function,
            line: line,
            timestamp: Date()
        )

        for destination in destinations {
            destination.log(entry)
        }
    }
}
