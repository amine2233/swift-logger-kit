import Foundation
@testable import LoggerKit

// MARK: - SpyFormatter

/// A ``LogFormatter`` that records every entry passed to it, for use in unit tests.
final class SpyFormatter: LogFormatter, @unchecked Sendable {
    private(set) var formattedEntries: [LogEntry] = []

    func format(_ entry: LogEntry) -> String {
        formattedEntries.append(entry)
        return "[\(entry.level.rawValue.uppercased())] \(entry.message)"
    }
}
