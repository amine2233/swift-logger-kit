#if canImport(Darwin)
import Logging
import XCTest
@testable import LoggerKit

final class StderrDestinationTests: XCTestCase {
    // MARK: - Filtering by minimum level

    func test_stderr_dropsEntriesBelowMinimumLevel() {
        let spy = SpyFormatter()
        let dest = LoggerDestinationStderr(
            id: "test.stderr",
            minimumLevel: .warning,
            rules: [],
            formatter: spy
        )

        dest.log(LogEntry(level: .debug, message: "debug", label: "t"))
        dest.log(LogEntry(level: .info, message: "info", label: "t"))

        XCTAssertEqual(spy.formattedEntries.count, 0, "debug and info should be filtered")
    }

    func test_stderr_logsEntriesAtOrAboveMinimumLevel() {
        let spy = SpyFormatter()
        let dest = LoggerDestinationStderr(
            id: "test.stderr",
            minimumLevel: .warning,
            rules: [],
            formatter: spy
        )

        dest.log(LogEntry(level: .warning, message: "warn", label: "t"))
        dest.log(LogEntry(level: .error, message: "err", label: "t"))
        dest.log(LogEntry(level: .critical, message: "crit", label: "t"))

        XCTAssertEqual(spy.formattedEntries.count, 3)
    }

    // MARK: - Rules

    func test_stderr_appliesLabelRule() {
        let spy = SpyFormatter()
        let dest = LoggerDestinationStderr(
            id: "test.stderr",
            minimumLevel: .trace,
            rules: [LogRuleLabel { $0 == "important" }],
            formatter: spy
        )

        dest.log(LogEntry(level: .error, message: "from other", label: "other"))
        dest.log(LogEntry(level: .error, message: "from important", label: "important"))

        XCTAssertEqual(spy.formattedEntries.count, 1)
        XCTAssertEqual(spy.formattedEntries.first?.label, "important")
    }

    func test_stderr_appliesLevelRangeRule() {
        let spy = SpyFormatter()
        let dest = LoggerDestinationStderr(
            id: "test.stderr",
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

    // MARK: - Factory

    func test_factory_stderr_hasDefaultValues() {
        let dest = LoggerFactory.darwinSyslogLoggerDestination()

        XCTAssertEqual(dest.id, "console.stderr")
        XCTAssertEqual(dest.minimumLevel, .warning)
        XCTAssertTrue(dest.rules.isEmpty)
    }

    func test_factory_stderr_acceptsCustomIdAndLevel() {
        let dest = LoggerFactory.darwinSyslogLoggerDestination(
            id: "my.stderr",
            minimumLevel: .error
        )

        XCTAssertEqual(dest.id, "my.stderr")
        XCTAssertEqual(dest.minimumLevel, .error)
    }
}
#endif
