import Logging
import XCTest
@testable import LoggerKit

final class SwiftLoggerTests: XCTestCase {
    // MARK: - LoggerDestinationMock

    func test_mock_capturesEntriesAboveMinimumLevel() {
        let mock = LoggerDestinationMock(minimumLevel: .warning)
        let appLogger = AppLoggerDefault()
        appLogger.addDestination(mock)

        let entry = LogEntry(level: .debug, message: "debug msg", label: "test")
        mock.log(entry)
        XCTAssertTrue(mock.entries.isEmpty, "debug should be filtered out when minimumLevel is warning")

        let warnEntry = LogEntry(level: .warning, message: "warn msg", label: "test")
        mock.log(warnEntry)
        XCTAssertEqual(mock.entries.count, 1)
    }

    func test_mock_containsHelper() {
        let mock = LoggerDestinationMock()
        mock.log(LogEntry(level: .error, message: "Network failed", label: "net"))
        XCTAssertTrue(mock.contains(level: .error, message: "Network"))
        XCTAssertFalse(mock.contains(level: .info, message: "Network"))
    }

    func test_mock_reset() {
        let mock = LoggerDestinationMock()
        mock.log(LogEntry(level: .info, message: "hello", label: "test"))
        XCTAssertEqual(mock.entries.count, 1)
        mock.reset()
        XCTAssertTrue(mock.entries.isEmpty)
    }

    func test_mock_entriesAtLevel() {
        let mock = LoggerDestinationMock()
        mock.log(LogEntry(level: .info, message: "info msg", label: "test"))
        mock.log(LogEntry(level: .error, message: "error msg", label: "test"))
        mock.log(LogEntry(level: .info, message: "info msg2", label: "test"))

        XCTAssertEqual(mock.entries(at: .info).count, 2)
        XCTAssertEqual(mock.entries(at: .error).count, 1)
        XCTAssertEqual(mock.entries(at: .debug).count, 0)
    }

    // MARK: - AppLogger registration

    func test_appLogger_addAndRemoveDestination() {
        let appLogger = AppLoggerDefault()
        let mock1 = LoggerDestinationMock(id: "mock1")
        let mock2 = LoggerDestinationMock(id: "mock2")

        appLogger.addDestination(mock1)
        appLogger.addDestination(mock2)
        XCTAssertEqual(appLogger.destinations.count, 2)

        appLogger.removeDestination(id: "mock1")
        XCTAssertEqual(appLogger.destinations.count, 1)
        XCTAssertEqual(appLogger.destinations.first?.id, "mock2")
    }

    func test_appLogger_replacesDestinationWithSameId() {
        let appLogger = AppLoggerDefault()
        let mock1 = LoggerDestinationMock(id: "console", minimumLevel: .debug)
        let mock2 = LoggerDestinationMock(id: "console", minimumLevel: .error)

        appLogger.addDestination(mock1)
        appLogger.addDestination(mock2)
        XCTAssertEqual(appLogger.destinations.count, 1)
        XCTAssertEqual(appLogger.destinations.first?.minimumLevel, .error)
    }

    // MARK: - MultiplexLogHandler integration

    func test_multiplexHandler_fansOutToAllDestinations() {
        let mock1 = LoggerDestinationMock(id: "m1")
        let mock2 = LoggerDestinationMock(id: "m2")

        var logger = Logger(label: "test") { label in
            LogHandlerMultiplex(label: label, destinations: [mock1, mock2])
        }
        logger.logLevel = .trace

        logger.info("hello world")

        XCTAssertEqual(mock1.entries.count, 1)
        XCTAssertEqual(mock2.entries.count, 1)
        XCTAssertEqual(mock1.entries.first?.message, "hello world")
    }

    func test_multiplexHandler_respectsDestinationMinimumLevel() {
        let verbose = LoggerDestinationMock(id: "verbose", minimumLevel: .trace)
        let errors = LoggerDestinationMock(id: "errors", minimumLevel: .error)

        var logger = Logger(label: "test") { label in
            LogHandlerMultiplex(label: label, destinations: [verbose, errors])
        }
        logger.logLevel = .trace

        logger.debug("debug")
        logger.error("error")

        XCTAssertEqual(verbose.entries.count, 2)
        XCTAssertEqual(errors.entries.count, 1)
    }

    func test_multiplexHandler_mergesMetadata() throws {
        let mock = LoggerDestinationMock()
        var logger = Logger(label: "test") { label in
            LogHandlerMultiplex(label: label, destinations: [mock])
        }
        logger[metadataKey: "requestId"] = "abc-123"
        logger.logLevel = .trace

        logger.info("request arrived", metadata: ["userId": "42"])

        let entry = try XCTUnwrap(mock.entries.first)
        XCTAssertEqual(entry.metadata?["requestId"], "abc-123")
        XCTAssertEqual(entry.metadata?["userId"], "42")
    }

    // MARK: - DefaultLogFormatter

    func test_defaultFormatter_includesLevelAndMessage() {
        let formatter = LogFormatterDefault(colorize: false)
        let entry = LogEntry(level: .warning, message: "test message", label: "MyModule")
        let output = formatter.format(entry)
        XCTAssertTrue(output.contains("[WARNING]"))
        XCTAssertTrue(output.contains("test message"))
        XCTAssertTrue(output.contains("[MyModule]"))
    }

    func test_defaultFormatter_colorized_containsANSICode() {
        let formatter = LogFormatterDefault(colorize: true)
        let entry = LogEntry(level: .info, message: "hello", label: "Test")
        let output = formatter.format(entry)
        // Blue ANSI escape for INFO
        XCTAssertTrue(
            output.contains(ANSIColor.blue.rawValue),
            "INFO badge should be wrapped in blue ANSI code"
        )
        XCTAssertTrue(output.contains(ANSIColor.reset.rawValue), "Output should contain reset code")
    }

    func test_ansiColor_applyWrapsAndResets() {
        let result = ANSIColor.blue.apply(to: "INFO")
        XCTAssertEqual(result, "\u{001B}[34mINFO\u{001B}[0m")
    }

    func test_logLevel_ansiColor_info_isBlue() {
        XCTAssertEqual(LogLevel.info.ansiColor, .blue)
    }

    // MARK: - LogRule

    func test_noVerboseRule_blocksTraceAndDebug() {
        let mock = LoggerDestinationMock(rules: [LogRuleNoVerbose()])

        mock.log(LogEntry(level: .trace, message: "trace", label: "t"))
        mock.log(LogEntry(level: .debug, message: "debug", label: "t"))
        mock.log(LogEntry(level: .info, message: "info", label: "t"))
        mock.log(LogEntry(level: .warning, message: "warning", label: "t"))

        XCTAssertEqual(mock.entries.count, 2, "Only info and warning should pass NoVerboseRule")
    }

    func test_noVerboseRule_fileDestination_receivesAll() {
        // File has no rule → captures trace + debug too
        let fileMock = LoggerDestinationMock(id: "file")
        let consoleMock = LoggerDestinationMock(id: "console", rules: [LogRuleNoVerbose()])

        let levels: [LogLevel] = [.trace, .debug, .info, .warning, .error]
        for level in levels {
            let entry = LogEntry(level: level, message: "\(level)", label: "t")
            fileMock.log(entry)
            consoleMock.log(entry)
        }

        XCTAssertEqual(fileMock.entries.count, 5, "File should capture all 5 levels")
        XCTAssertEqual(consoleMock.entries.count, 3, "Console should only show info, warning, error")
    }

    func test_levelRangeRule_restrictsBand() {
        let mock = LoggerDestinationMock(rules: [LogRuleLevel(.info ... .warning)])

        mock.log(LogEntry(level: .debug, message: "", label: "t"))
        mock.log(LogEntry(level: .info, message: "", label: "t"))
        mock.log(LogEntry(level: .notice, message: "", label: "t"))
        mock.log(LogEntry(level: .warning, message: "", label: "t"))
        mock.log(LogEntry(level: .error, message: "", label: "t"))

        XCTAssertEqual(mock.entries.count, 3) // info, notice, warning
    }

    func test_labelRule_filtersbyLabel() {
        let mock = LoggerDestinationMock(rules: [LogRuleLabel { $0.hasPrefix("Payment") }])

        mock.log(LogEntry(level: .info, message: "charged", label: "PaymentService"))
        mock.log(LogEntry(level: .info, message: "loaded", label: "CartService"))

        XCTAssertEqual(mock.entries.count, 1)
        XCTAssertEqual(mock.entries.first?.label, "PaymentService")
    }

    func test_multipleRules_allMustPass() {
        // Both NoVerboseRule AND LabelRule must pass
        let mock = LoggerDestinationMock(rules: [
            LogRuleNoVerbose(),
            LogRuleLabel { $0 == "Auth" }
        ])

        mock.log(LogEntry(level: .debug, message: "", label: "Auth")) // blocked by NoVerbose
        mock.log(LogEntry(level: .info, message: "", label: "Cart")) // blocked by Label
        mock.log(LogEntry(level: .info, message: "", label: "Auth")) // passes both

        XCTAssertEqual(mock.entries.count, 1)
    }
}
