import LoggerKit
import XCTest
@testable import LoggerKitSyslog

final class SyslogLogHandlerTests: XCTestCase {
    // MARK: - Default values

    func test_syslog_hasDefaultValues() {
        let dest = LoggerDestinationSyslog()

        XCTAssertEqual(dest.id, "syslog")
        XCTAssertEqual(dest.minimumLevel, .info)
        XCTAssertTrue(dest.rules.isEmpty)
    }

    func test_syslog_acceptsCustomValues() {
        let dest = LoggerDestinationSyslog(
            id: "custom.syslog",
            minimumLevel: .error,
            rules: []
        )

        XCTAssertEqual(dest.id, "custom.syslog")
        XCTAssertEqual(dest.minimumLevel, .error)
    }

    // MARK: - shouldLog

    func test_syslog_shouldLog_respectsMinimumLevel() {
        let dest = LoggerDestinationSyslog(minimumLevel: .warning)

        XCTAssertFalse(dest.shouldLog(LogEntry(level: .trace, message: "", label: "t")))
        XCTAssertFalse(dest.shouldLog(LogEntry(level: .debug, message: "", label: "t")))
        XCTAssertFalse(dest.shouldLog(LogEntry(level: .info, message: "", label: "t")))
        XCTAssertTrue(dest.shouldLog(LogEntry(level: .warning, message: "", label: "t")))
        XCTAssertTrue(dest.shouldLog(LogEntry(level: .error, message: "", label: "t")))
        XCTAssertTrue(dest.shouldLog(LogEntry(level: .critical, message: "", label: "t")))
    }

    func test_syslog_shouldLog_respectsLabelRule() {
        let dest = LoggerDestinationSyslog(
            minimumLevel: .trace,
            rules: [LogRuleLabel { $0.hasPrefix("System") }]
        )

        XCTAssertTrue(dest.shouldLog(LogEntry(level: .info, message: "", label: "SystemCore")))
        XCTAssertFalse(dest.shouldLog(LogEntry(level: .info, message: "", label: "AppUI")))
    }

    // MARK: - log() does not crash

    func test_syslog_doesNotCrashOnLog() {
        let dest = LoggerDestinationSyslog()

        // Entries at or above the default minimum (.info) are forwarded to syslog
        dest.log(LogEntry(level: .info, message: "info msg", label: "test"))
        dest.log(LogEntry(level: .warning, message: "warn msg", label: "test"))
        dest.log(LogEntry(level: .critical, message: "critical msg", label: "test"))
    }

    func test_syslog_doesNotCrashOnFilteredLog() {
        let dest = LoggerDestinationSyslog(minimumLevel: .error)

        // These entries are below the minimum and are silently dropped
        dest.log(LogEntry(level: .debug, message: "debug", label: "test"))
        dest.log(LogEntry(level: .info, message: "info", label: "test"))
    }

    // MARK: - Factory defaults

    func test_factory_syslog_hasDefaultValues() {
        let dest = LoggerFactory.syslogLoggerDestination()

        XCTAssertEqual(dest.id, "syslog")
        XCTAssertEqual(dest.minimumLevel, .info)
        XCTAssertTrue(dest.rules.isEmpty)
    }
}
