import XCTest
@testable import LoggerKit

final class ConsoleDestinationTests: XCTestCase {
    // MARK: - Filtering by minimum level

    func test_console_dropsEntriesBelowMinimumLevel() {
        let spy = SpyFormatter()
        let dest = LoggerDestinationConsole(
            id: "test.console",
            minimumLevel: .warning,
            rules: [],
            formatter: spy
        )

        dest.log(LogEntry(level: .debug, message: "debug msg", label: "t"))
        dest.log(LogEntry(level: .info, message: "info msg", label: "t"))

        XCTAssertEqual(spy.formattedEntries.count, 0, "debug and info should be filtered")
    }

    func test_console_logsEntriesAtOrAboveMinimumLevel() {
        let spy = SpyFormatter()
        let dest = LoggerDestinationConsole(
            id: "test.console",
            minimumLevel: .info,
            rules: [],
            formatter: spy
        )

        dest.log(LogEntry(level: .info, message: "info", label: "t"))
        dest.log(LogEntry(level: .warning, message: "warn", label: "t"))
        dest.log(LogEntry(level: .error, message: "err", label: "t"))

        XCTAssertEqual(spy.formattedEntries.count, 3)
    }

    // MARK: - Rules

    func test_console_appliesNoVerboseRule() {
        let spy = SpyFormatter()
        let dest = LoggerDestinationConsole(
            id: "test.console",
            minimumLevel: .trace,
            rules: [LogRuleNoVerbose()],
            formatter: spy
        )

        dest.log(LogEntry(level: .trace, message: "trace", label: "t"))
        dest.log(LogEntry(level: .debug, message: "debug", label: "t"))
        dest.log(LogEntry(level: .info, message: "info", label: "t"))

        XCTAssertEqual(spy.formattedEntries.count, 1)
        XCTAssertEqual(spy.formattedEntries.first?.level, .info)
    }

    func test_console_appliesLabelRule() {
        let spy = SpyFormatter()
        let dest = LoggerDestinationConsole(
            id: "test.console",
            minimumLevel: .trace,
            rules: [LogRuleLabel { $0.hasPrefix("Auth") }],
            formatter: spy
        )

        dest.log(LogEntry(level: .info, message: "auth event", label: "AuthService"))
        dest.log(LogEntry(level: .info, message: "cart event", label: "CartService"))

        XCTAssertEqual(spy.formattedEntries.count, 1)
        XCTAssertEqual(spy.formattedEntries.first?.label, "AuthService")
    }

    // MARK: - Factory

    func test_factory_console_hasDefaultValues() {
        let dest = LoggerFactory.consoleLoggerDestination()

        XCTAssertEqual(dest.id, "console.stdout")
        XCTAssertEqual(dest.minimumLevel, .debug)
        XCTAssertTrue(dest.rules.isEmpty)
    }

    func test_factory_console_acceptsCustomIdAndLevel() {
        let dest = LoggerFactory.consoleLoggerDestination(
            id: "my.console",
            minimumLevel: .error
        )

        XCTAssertEqual(dest.id, "my.console")
        XCTAssertEqual(dest.minimumLevel, .error)
    }
}
