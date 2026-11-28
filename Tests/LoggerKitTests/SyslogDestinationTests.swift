#if canImport(Darwin)
import XCTest
@testable import LoggerKit

final class SyslogDestinationTests: XCTestCase {
    // MARK: - Default values

    func test_syslog_hasDefaultValues() {
        let dest = LoggerDestinationSyslogDarwin()

        XCTAssertEqual(dest.id, "syslog")
        XCTAssertEqual(dest.minimumLevel, .info)
        XCTAssertTrue(dest.rules.isEmpty)
    }

    func test_syslog_acceptsCustomValues() {
        let dest = LoggerDestinationSyslogDarwin(
            id: "custom.syslog",
            minimumLevel: .error,
            rules: []
        )

        XCTAssertEqual(dest.id, "custom.syslog")
        XCTAssertEqual(dest.minimumLevel, .error)
    }

    // MARK: - shouldLog

    func test_syslog_shouldLog_respectsMinimumLevel() {
        let dest = LoggerDestinationSyslogDarwin(minimumLevel: .warning)

        XCTAssertFalse(dest.shouldLog(LogEntry(level: .trace, message: "", label: "t")))
        XCTAssertFalse(dest.shouldLog(LogEntry(level: .debug, message: "", label: "t")))
        XCTAssertFalse(dest.shouldLog(LogEntry(level: .info, message: "", label: "t")))
        XCTAssertTrue(dest.shouldLog(LogEntry(level: .warning, message: "", label: "t")))
        XCTAssertTrue(dest.shouldLog(LogEntry(level: .error, message: "", label: "t")))
        XCTAssertTrue(dest.shouldLog(LogEntry(level: .critical, message: "", label: "t")))
    }

    func test_syslog_shouldLog_respectsLabelRule() {
        let dest = LoggerDestinationSyslogDarwin(
            minimumLevel: .trace,
            rules: [LogRuleLabel { $0.hasPrefix("System") }]
        )

        XCTAssertTrue(dest.shouldLog(LogEntry(level: .info, message: "", label: "SystemCore")))
        XCTAssertFalse(dest.shouldLog(LogEntry(level: .info, message: "", label: "AppUI")))
    }

    // MARK: - log() does not crash

    func test_syslog_doesNotCrashOnLog() {
        let dest = LoggerDestinationSyslogDarwin()

        // Entries at or above the default minimum (.info) are forwarded to syslog
        dest.log(LogEntry(level: .info, message: "info msg", label: "test"))
        dest.log(LogEntry(level: .warning, message: "warn msg", label: "test"))
        dest.log(LogEntry(level: .critical, message: "critical msg", label: "test"))
    }

    func test_syslog_doesNotCrashOnFilteredLog() {
        let dest = LoggerDestinationSyslogDarwin(minimumLevel: .error)

        // These entries are below the minimum and should be silently dropped
        dest.log(LogEntry(level: .debug, message: "debug", label: "test"))
        dest.log(LogEntry(level: .info, message: "info", label: "test"))
    }
}
#endif
