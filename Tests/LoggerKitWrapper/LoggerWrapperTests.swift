import Foundation
import Logging
import XCTest
@testable import LoggerKit
@testable import LoggingKitWrapper

final class LoggerWrapperDefaultTests: XCTestCase {
    private var mock: LoggerDestinationMock!
    private var wrapper: LoggerWrapperDefault!

    override func setUp() {
        super.setUp()
        mock = LoggerDestinationMock()
        wrapper = LoggerWrapperDefault(appLogger: MockAppLogger(destination: mock))
    }

    // MARK: - Type-based routing

    func test_debug_forType_routesToDebugLevel() {
        wrapper.debug(for: String.self, message: "debug msg")

        XCTAssertEqual(mock.entries.count, 1)
        XCTAssertEqual(mock.entries.first?.level, .debug)
    }

    func test_info_forType_routesToInfoLevel() {
        wrapper.info(for: String.self, message: "info msg")

        XCTAssertEqual(mock.entries.count, 1)
        XCTAssertEqual(mock.entries.first?.level, .info)
    }

    func test_warning_forType_routesToWarningLevel() {
        wrapper.warning(for: String.self, message: "warning msg")

        XCTAssertEqual(mock.entries.count, 1)
        XCTAssertEqual(mock.entries.first?.level, .warning)
    }

    func test_error_forType_routesToErrorLevel() {
        wrapper.error(for: String.self, message: "error msg")

        XCTAssertEqual(mock.entries.count, 1)
        XCTAssertEqual(mock.entries.first?.level, .error)
    }

    func test_trace_forType_routesToTraceLevel() {
        wrapper.trace(for: String.self, message: "trace msg")

        XCTAssertEqual(mock.entries.count, 1)
        XCTAssertEqual(mock.entries.first?.level, .trace)
    }

    func test_notice_forType_routesToNoticeLevel() {
        wrapper.notice(for: String.self, message: "notice msg")

        XCTAssertEqual(mock.entries.count, 1)
        XCTAssertEqual(mock.entries.first?.level, .notice)
    }

    func test_critical_forType_routesToCriticalLevel() {
        wrapper.critical(for: String.self, message: "critical msg")

        XCTAssertEqual(mock.entries.count, 1)
        XCTAssertEqual(mock.entries.first?.level, .critical)
    }

    // MARK: - Label-based routing

    func test_debug_forLabel_routesToDebugLevel() {
        wrapper.debug("debug msg", label: "MyService")

        XCTAssertEqual(mock.entries.count, 1)
        XCTAssertEqual(mock.entries.first?.level, .debug)
    }

    func test_info_forLabel_routesToInfoLevel() {
        wrapper.info("info msg", label: "MyService")

        XCTAssertEqual(mock.entries.count, 1)
        XCTAssertEqual(mock.entries.first?.level, .info)
    }

    func test_warning_forLabel_routesToWarningLevel() {
        wrapper.warning("warning msg", label: "MyService")

        XCTAssertEqual(mock.entries.count, 1)
        XCTAssertEqual(mock.entries.first?.level, .warning)
    }

    func test_error_forLabel_routesToErrorLevel() {
        wrapper.error("error msg", label: "MyService")

        XCTAssertEqual(mock.entries.count, 1)
        XCTAssertEqual(mock.entries.first?.level, .error)
    }

    func test_trace_forLabel_routesToTraceLevel() {
        wrapper.trace("trace msg", label: "MyService")

        XCTAssertEqual(mock.entries.count, 1)
        XCTAssertEqual(mock.entries.first?.level, .trace)
    }

    func test_notice_forLabel_routesToNoticeLevel() {
        wrapper.notice("notice msg", label: "MyService")

        XCTAssertEqual(mock.entries.count, 1)
        XCTAssertEqual(mock.entries.first?.level, .notice)
    }

    func test_critical_forLabel_routesToCriticalLevel() {
        wrapper.critical("critical msg", label: "MyService")

        XCTAssertEqual(mock.entries.count, 1)
        XCTAssertEqual(mock.entries.first?.level, .critical)
    }

    // MARK: - Label derivation

    func test_forType_usesTypeNameAsLabel() {
        struct PaymentService {}
        wrapper.info(for: PaymentService.self, message: "started")

        XCTAssertEqual(mock.entries.first?.label, "PaymentService")
    }

    func test_forLabel_usesProvidedLabel() {
        wrapper.info("started", label: "PaymentService")

        XCTAssertEqual(mock.entries.first?.label, "PaymentService")
    }

    // MARK: - Metadata

    func test_metadata_isForwardedForTypeBasedCall() throws {
        wrapper.info(for: String.self, message: "msg", metadata: ["env": "test"])

        let entry = try XCTUnwrap(mock.entries.first)
        XCTAssertEqual(entry.metadata?["env"], "test")
    }

    func test_metadata_isForwardedForLabelBasedCall() throws {
        wrapper.error("failed", metadata: ["code": "404"], label: "NetworkService")

        let entry = try XCTUnwrap(mock.entries.first)
        XCTAssertEqual(entry.metadata?["code"], "404")
    }

    func test_nilMetadata_producesNoMetadataInEntry() {
        wrapper.info(for: String.self, message: "msg", metadata: nil)

        XCTAssertNil(mock.entries.first?.metadata)
    }

    // MARK: - Message content

    func test_forType_messageContentIsPreserved() {
        wrapper.warning(for: String.self, message: "something went wrong")

        XCTAssertTrue(mock.contains(level: .warning, message: "something went wrong"))
    }

    func test_forLabel_messageContentIsPreserved() {
        wrapper.error("connection refused", label: "NetworkLayer")

        XCTAssertTrue(mock.contains(level: .error, message: "connection refused"))
    }
}

// MARK: - MockAppLogger

private final class MockAppLogger: AppLogger, @unchecked Sendable {
    private let destination: LoggerDestinationMock

    init(destination: LoggerDestinationMock) {
        self.destination = destination
    }

    var destinations: [any LoggerDestination] {
        [destination]
    }

    func addDestination(_: any LoggerDestination) {}

    @discardableResult
    func removeDestination(id _: String) -> (any LoggerDestination)? {
        nil
    }

    func bootstrap() {}

    func logger(for label: String) -> Logger {
        var log = Logger(label: label) { label in
            LogHandlerMultiplex(label: label, destinations: [destination])
        }
        log.logLevel = .trace
        return log
    }

    func logger<T>(for type: T.Type) -> Logger {
        logger(for: String(describing: type))
    }
}

// MARK: - LoggerDestinationBuilderTests

final class LoggerDestinationBuilderTests: XCTestCase {
    // MARK: - Single destination

    func test_singleDestination_buildsCorrectly() {
        let destinations = LoggerDestinationBuilder.buildBlock(
            [LoggerFactory.consoleLoggerDestination()]
        )

        XCTAssertEqual(destinations.count, 1)
        XCTAssertEqual(destinations[0].id, "console.stdout")
    }

    // MARK: - Multiple destinations

    func test_multipleDestinations_buildsCorrectly() {
        let destinations = LoggerDestinationBuilder.buildBlock(
            [
                LoggerFactory.consoleLoggerDestination(),
                LoggerFactory.consoleLoggerDestination(id: "console2")
            ]
        )

        XCTAssertEqual(destinations.count, 2)
        XCTAssertEqual(destinations[0].id, "console.stdout")
        XCTAssertEqual(destinations[1].id, "console2")
    }

    // MARK: - Optional destinations

    func test_optionalDestination_whenTrue_includesDestination() {
        let verbose = true

        let destinations = LoggerDestinationBuilder.buildOptional(
            verbose ? [LoggerFactory.consoleLoggerDestination(id: "verbose")] : nil
        )

        XCTAssertEqual(destinations.count, 1)
        XCTAssertEqual(destinations[0].id, "verbose")
    }

    func test_optionalDestination_whenFalse_excludesDestination() {
        let verbose = false

        let destinations = LoggerDestinationBuilder.buildOptional(
            verbose ? [LoggerFactory.consoleLoggerDestination(id: "verbose")] : nil
        )

        XCTAssertEqual(destinations.count, 0)
    }

    // MARK: - Either destinations

    func test_eitherDestination_firstBranch() {
        let destinations = LoggerDestinationBuilder.buildEither(
            first: [LoggerFactory.consoleLoggerDestination(id: "first")]
        )

        XCTAssertEqual(destinations.count, 1)
        XCTAssertEqual(destinations[0].id, "first")
    }

    func test_eitherDestination_secondBranch() {
        let destinations = LoggerDestinationBuilder.buildEither(
            second: [LoggerFactory.consoleLoggerDestination(id: "second")]
        )

        XCTAssertEqual(destinations.count, 1)
        XCTAssertEqual(destinations[0].id, "second")
    }

    // MARK: - Array flattening

    func test_arrayFlattening_flattensCorrectly() {
        let destinations = LoggerDestinationBuilder.buildArray([
            [LoggerFactory.consoleLoggerDestination(id: "first")],
            [LoggerFactory.consoleLoggerDestination(id: "second")],
            [LoggerFactory.consoleLoggerDestination(id: "third")]
        ])

        XCTAssertEqual(destinations.count, 3)
        XCTAssertEqual(destinations[0].id, "first")
        XCTAssertEqual(destinations[1].id, "second")
        XCTAssertEqual(destinations[2].id, "third")
    }

    // MARK: - Expression building

    func test_buildExpression_singleDestination() {
        let destinations = LoggerDestinationBuilder.buildExpression(
            LoggerFactory.consoleLoggerDestination()
        )

        XCTAssertEqual(destinations.count, 1)
    }

    func test_buildExpression_destinationArray() {
        let destinations = LoggerDestinationBuilder.buildExpression([
            LoggerFactory.consoleLoggerDestination(id: "first"),
            LoggerFactory.consoleLoggerDestination(id: "second")
        ])

        XCTAssertEqual(destinations.count, 2)
    }
}

// MARK: - LoggerWrapperFactoryDSLTests

final class LoggerWrapperFactoryDSLTests: XCTestCase {
    func test_makeLoggerKitWithDSL_ifElseDestination() throws {
        let useFile = true
        let tempDir = FileManager.default.temporaryDirectory
        let tempFile = tempDir.appendingPathComponent("test-\(UUID()).log")
        defer { try? FileManager.default.removeItem(at: tempFile) }

        let wrapper = try LoggerWrapperFactory.makeLoggerKit(for: "TestApp") {
            LoggerFactory.consoleLoggerDestination(id: "verbose-console")
            if useFile {
                try LoggerFactory.fileLoggerDestination(fileURL: tempFile)
            } else {
                LoggerFactory.consoleLoggerDestination()
            }
        }

        XCTAssertNotNil(wrapper)
    }
}
