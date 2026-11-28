import XCTest
@testable import LoggerKit

final class FileDestinationTests: XCTestCase {
    private var tempURL: URL!

    override func setUp() {
        super.setUp()
        tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString + ".log")
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: tempURL)
        super.tearDown()
    }

    // MARK: - Write behaviour

    func test_file_writesEntryContentToFile() throws {
        let dest = try LoggerFactory.fileLoggerDestination(fileURL: tempURL)
        dest.log(LogEntry(level: .info, message: "hello world", label: "test"))

        waitForFileWrite(dest)

        let content = try String(contentsOf: tempURL, encoding: .utf8)
        XCTAssertTrue(content.contains("hello world"))
        XCTAssertTrue(content.contains("[INFO]"))
        XCTAssertTrue(content.contains("[test]"))
    }

    func test_file_appendsMultipleEntries() throws {
        let dest = try LoggerFactory.fileLoggerDestination(fileURL: tempURL)
        dest.log(LogEntry(level: .info, message: "first line", label: "test"))
        dest.log(LogEntry(level: .error, message: "second line", label: "test"))

        waitForFileWrite(dest)

        let content = try String(contentsOf: tempURL, encoding: .utf8)
        XCTAssertTrue(content.contains("first line"))
        XCTAssertTrue(content.contains("second line"))
    }

    // MARK: - Filtering by minimum level

    func test_file_dropsEntriesBelowMinimumLevel() throws {
        let dest = try LoggerFactory.fileLoggerDestination(
            fileURL: tempURL,
            minimumLevel: .warning
        )
        dest.log(LogEntry(level: .debug, message: "should be dropped", label: "test"))

        waitForFileWrite(dest)

        let content = try String(contentsOf: tempURL, encoding: .utf8)
        XCTAssertFalse(content.contains("should be dropped"))
    }

    // MARK: - Rules

    func test_file_appliesLabelRule() throws {
        let dest = try LoggerFactory.fileLoggerDestination(
            fileURL: tempURL,
            rules: [LogRuleLabel { $0 == "allowed" }]
        )
        dest.log(LogEntry(level: .info, message: "blocked msg", label: "other"))
        dest.log(LogEntry(level: .info, message: "allowed msg", label: "allowed"))

        waitForFileWrite(dest)

        let content = try String(contentsOf: tempURL, encoding: .utf8)
        XCTAssertFalse(content.contains("blocked msg"))
        XCTAssertTrue(content.contains("allowed msg"))
    }

    // MARK: - Override behaviour

    func test_file_overrideReplacesExistingContent() throws {
        try "old content\n".write(to: tempURL, atomically: true, encoding: .utf8)

        let dest = try LoggerFactory.fileLoggerDestination(
            fileURL: tempURL,
            fileOverride: true
        )
        dest.log(LogEntry(level: .info, message: "new entry", label: "test"))

        waitForFileWrite(dest)

        let content = try String(contentsOf: tempURL, encoding: .utf8)
        XCTAssertFalse(content.contains("old content"), "override should clear previous content")
        XCTAssertTrue(content.contains("new entry"))
    }

    func test_file_noOverrideAppendsToExistingFile() throws {
        try "old content\n".write(to: tempURL, atomically: true, encoding: .utf8)

        let dest = try LoggerFactory.fileLoggerDestination(
            fileURL: tempURL,
            fileOverride: false
        )
        dest.log(LogEntry(level: .info, message: "appended entry", label: "test"))

        waitForFileWrite(dest)

        let content = try String(contentsOf: tempURL, encoding: .utf8)
        XCTAssertTrue(content.contains("old content"), "existing content must be preserved")
        XCTAssertTrue(content.contains("appended entry"))
    }

    // MARK: - Formatter injection

    func test_file_usesInjectedFormatter() throws {
        let spy = SpyFormatter()
        let dest = try LoggerFactory.fileLoggerDestination(
            fileURL: tempURL,
            formatter: spy
        )
        dest.log(LogEntry(level: .info, message: "formatted msg", label: "test"))

        // format() is called synchronously inside log() before the async file write
        XCTAssertEqual(spy.formattedEntries.count, 1)
        XCTAssertEqual(spy.formattedEntries.first?.message, "formatted msg")
    }

    // MARK: - Factory defaults

    func test_factory_file_hasDefaultValues() throws {
        let dest = try LoggerFactory.fileLoggerDestination(fileURL: tempURL)

        XCTAssertEqual(dest.id, "file")
        XCTAssertEqual(dest.minimumLevel, .debug)
        XCTAssertTrue(dest.rules.isEmpty)
    }

    // MARK: - Helpers

    /// Blocks until the destination's internal dispatch queue has flushed all pending writes.
    private func waitForFileWrite(_ dest: any LoggerDestination) {
        (dest as? LoggerDestinationFile)?.flush()
    }
}
