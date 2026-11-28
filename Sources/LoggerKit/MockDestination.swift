import Foundation
import Logging

// MARK: - LoggerDestinationMock

/// An in-memory `LoggerDestination` for unit testing.
///
/// ```swift
/// let mock = LoggerDestinationMock()
/// AppLogger.shared.addDestination(mock)
///
/// // … call production code …
///
/// XCTAssertEqual(mock.entries.count, 1)
/// XCTAssertEqual(mock.entries.first?.level, .error)
/// XCTAssertTrue(mock.contains(level: .error, message: "Something failed"))
/// ```
package final class LoggerDestinationMock: LoggerDestination, @unchecked Sendable {
    // MARK: LoggerDestination

    package let id: String
    package var minimumLevel: LogLevel
    package var rules: [any LogRule]

    // MARK: Captured entries

    private let lock = NSLock()
    private var _entries: [LogEntry] = []

    /// All captured log entries (thread-safe read).
    package var entries: [LogEntry] {
        lock.withLock { _entries }
    }

    // MARK: Init

    package init(id: String = "mock", minimumLevel: LogLevel = .trace, rules: [any LogRule] = []) {
        self.id = id
        self.minimumLevel = minimumLevel
        self.rules = rules
    }

    // MARK: LoggerDestination

    package func log(_ entry: LogEntry) {
        guard shouldLog(entry) else { return }

        lock.withLock { _entries.append(entry) }
    }

    // MARK: Helpers

    /// Remove all captured entries.
    package func reset() {
        lock.withLock { _entries.removeAll() }
    }

    /// Returns true if at least one entry matches the given level and message substring.
    package func contains(level: LogLevel, message: String) -> Bool {
        entries.contains { $0.level == level && $0.message.contains(message) }
    }

    /// All entries at a given level.
    package func entries(at level: LogLevel) -> [LogEntry] {
        entries.filter { $0.level == level }
    }
}

// MARK: - NSLock convenience

extension NSLock {
    fileprivate func withLock<T>(_ body: () -> T) -> T {
        lock()
        defer { unlock() }
        return body()
    }
}
