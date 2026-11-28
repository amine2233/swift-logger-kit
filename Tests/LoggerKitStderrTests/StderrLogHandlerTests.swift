import LoggerKit
import XCTest
@testable import LoggerKitStderr

final class StderrLogHandlerTests: XCTestCase {
    // MARK: - Default values

    func test_stderr_hasDefaultValues() {
        let dest = LoggerDestinationStderr()

        XCTAssertEqual(dest.id, "console.stderr")
        XCTAssertEqual(dest.minimumLevel, .warning)
        XCTAssertTrue(dest.rules.isEmpty)
    }

    func test_stderr_acceptsCustomValues() {
        let dest = LoggerDestinationStderr(
            id: "custom.stderr",
            minimumLevel: .error,
            rules: []
        )

        XCTAssertEqual(dest.id, "custom.stderr")
        XCTAssertEqual(dest.minimumLevel, .error)
    }

    // MARK: - shouldLog

    func test_stderr_shouldLog_respectsMinimumLevel() {
        let dest = LoggerDestinationStderr(minimumLevel: .warning)

        XCTAssertFalse(dest.shouldLog(LogEntry(level: .trace, message: "", label: "t")))
        XCTAssertFalse(dest.shouldLog(LogEntry(level: .debug, message: "", label: "t")))
        XCTAssertFalse(dest.shouldLog(LogEntry(level: .info, message: "", label: "t")))
        XCTAssertTrue(dest.shouldLog(LogEntry(level: .warning, message: "", label: "t")))
        XCTAssertTrue(dest.shouldLog(LogEntry(level: .error, message: "", label: "t")))
        XCTAssertTrue(dest.shouldLog(LogEntry(level: .critical, message: "", label: "t")))
    }

    func test_stderr_shouldLog_respectsLabelRule() {
        let dest = LoggerDestinationStderr(
            minimumLevel: .trace,
            rules: [LogRuleLabel { $0 == "important" }]
        )

        XCTAssertTrue(dest.shouldLog(LogEntry(level: .error, message: "", label: "important")))
        XCTAssertFalse(dest.shouldLog(LogEntry(level: .error, message: "", label: "other")))
    }

    // MARK: - Formatter

    func test_stderr_dropsEntriesBelowMinimumLevel() {
        let spy = SpyFormatter()
        let dest = LoggerDestinationStderr(minimumLevel: .warning, rules: [], formatter: spy)

        dest.log(LogEntry(level: .debug, message: "debug", label: "t"))
        dest.log(LogEntry(level: .info, message: "info", label: "t"))

        XCTAssertEqual(spy.formattedEntries.count, 0)
    }

    func test_stderr_logsEntriesAtOrAboveMinimumLevel() {
        let spy = SpyFormatter()
        let dest = LoggerDestinationStderr(minimumLevel: .warning, rules: [], formatter: spy)

        dest.log(LogEntry(level: .warning, message: "warn", label: "t"))
        dest.log(LogEntry(level: .error, message: "err", label: "t"))
        dest.log(LogEntry(level: .critical, message: "crit", label: "t"))

        XCTAssertEqual(spy.formattedEntries.count, 3)
    }

    func test_stderr_appliesLabelRule() {
        let spy = SpyFormatter()
        let dest = LoggerDestinationStderr(
            minimumLevel: .trace,
            rules: [LogRuleLabel { $0 == "important" }],
            formatter: spy
        )

        dest.log(LogEntry(level: .error, message: "other", label: "other"))
        dest.log(LogEntry(level: .error, message: "important", label: "important"))

        XCTAssertEqual(spy.formattedEntries.count, 1)
        XCTAssertEqual(spy.formattedEntries.first?.label, "important")
    }

    func test_stderr_appliesLevelRangeRule() {
        let spy = SpyFormatter()
        let dest = LoggerDestinationStderr(
            minimumLevel: .trace,
            rules: [LogRuleLevel(.warning ... .error)],
            formatter: spy
        )

        dest.log(LogEntry(level: .info, message: "info", label: "t"))
        dest.log(LogEntry(level: .warning, message: "warn", label: "t"))
        dest.log(LogEntry(level: .error, message: "error", label: "t"))
        dest.log(LogEntry(level: .critical, message: "critical", label: "t"))

        XCTAssertEqual(spy.formattedEntries.count, 2) // warning + error only
    }

    // MARK: - log() does not crash

    func test_stderr_doesNotCrashOnLog() {
        let dest = LoggerDestinationStderr()

        // Entries at or above the default minimum (.warning) are forwarded to stderr
        dest.log(LogEntry(level: .warning, message: "warn msg", label: "test"))
        dest.log(LogEntry(level: .error, message: "error msg", label: "test"))
        dest.log(LogEntry(level: .critical, message: "critical msg", label: "test"))
    }

    func test_stderr_doesNotCrashOnFilteredLog() {
        let dest = LoggerDestinationStderr(minimumLevel: .error)

        // These entries are below the minimum and are silently dropped
        dest.log(LogEntry(level: .debug, message: "debug", label: "test"))
        dest.log(LogEntry(level: .info, message: "info", label: "test"))
    }

    // MARK: - Factory defaults

    // On Darwin, LoggerKit provides stderrLoggerDestination(); on Linux, LoggingKitStderr does.
    // Both share the same defaults, so this test is valid on both platforms.

    func test_factory_stderr_hasDefaultValues() {
        let dest = LoggerFactory.stderrLoggerDestination()

        XCTAssertEqual(dest.id, "console.stderr")
        XCTAssertEqual(dest.minimumLevel, .warning)
        XCTAssertTrue(dest.rules.isEmpty)
    }

    func test_factory_stderr_acceptsCustomIdAndLevel() {
        let dest = LoggerFactory.stderrLoggerDestination(id: "my.stderr", minimumLevel: .error)

        XCTAssertEqual(dest.id, "my.stderr")
        XCTAssertEqual(dest.minimumLevel, .error)
    }
}

// MARK: - Helpers

private final class SpyFormatter: LogFormatter, @unchecked Sendable {
    private(set) var formattedEntries: [LogEntry] = []

    func format(_ entry: LogEntry) -> String {
        formattedEntries.append(entry)
        return "[\(entry.level)] \(entry.message)"
    }
}
