import Foundation
import Logging

// MARK: - AppLogger

/// The AppLogger protocol
public protocol AppLogger: Sendable {
    var destinations: [any LoggerDestination] { get }
    func addDestination(_ destination: any LoggerDestination)
    func removeDestination(id: String) -> (any LoggerDestination)?
    func bootstrap()
    func logger(for label: String) -> Logger
    func logger<T>(for type: T.Type) -> Logger
}

/// Central registry. Configure once at app startup; call `logger(for:)` everywhere else.
///
/// ```swift
/// // Setup (once, e.g. in AppDelegate / @main)
/// AppLogger.shared.addDestination(ConsoleDestination())
/// AppLogger.shared.addDestination(StderrDestination(minimumLevel: .warning))
/// AppLogger.shared.addDestination(try FileDestination(fileURL: logsURL))
/// AppLogger.shared.bootstrap()   // hooks into swift-log's LoggingSystem
///
/// // Usage
/// let log = AppLogger.shared.logger(for: "MyFeature")
/// log.info("Hello")
/// ```
public final class AppLoggerDefault: AppLogger, @unchecked Sendable {
    // MARK: Singleton

    public static let shared = AppLoggerDefault()

    // MARK: Private state

    private var _destinations: [String: any LoggerDestination] = [:]
    private let lock = NSLock()
    private var bootstrapped = false

    // MARK: Init

    public init() {}

    // MARK: Destination Registration

    /// Add or replace a destination (identified by its `id`).
    public func addDestination(_ destination: any LoggerDestination) {
        lock.withLock {
            _destinations[destination.id] = destination
        }
    }

    /// Remove a destination by id.
    @discardableResult
    public func removeDestination(id: String) -> (any LoggerDestination)? {
        lock.withLock {
            _destinations.removeValue(forKey: id)
        }
    }

    /// All currently registered destinations.
    public var destinations: [any LoggerDestination] {
        lock.withLock { Array(_destinations.values) }
    }

    // MARK: Bootstrapping

    /// Bootstrap swift-log's `LoggingSystem` so that every `Logger` created
    /// anywhere in the process uses these destinations.
    /// Call this **once** before creating any `Logger`.
    public func bootstrap() {
        lock.withLock {
            guard !bootstrapped else { return }

            bootstrapped = true
        }
        let dests = destinations
        LoggingSystem.bootstrap { label in
            LogHandlerMultiplex(label: label, destinations: dests)
        }
    }

    // MARK: Factory

    /// Create a swift-log `Logger` labelled with the given subsystem string.
    /// If `bootstrap()` has not been called yet, the system default handler is used.
    public func logger(for label: String) -> Logger {
        Logger(label: label)
    }

    /// Convenience: create a logger labelled after a type.
    public func logger<T>(for type: T.Type) -> Logger {
        logger(for: String(describing: type))
    }
}

// MARK: - NSLock convenience

extension NSLock {
    @discardableResult
    fileprivate func withLock<T>(_ body: () -> T) -> T {
        lock()
        defer { unlock() }
        return body()
    }
}

extension String {
    /// Converts the string to a `Logger.Message` for use with swift-log.
    public var message: Logger.Message {
        Logger.Message(stringLiteral: self)
    }
}
