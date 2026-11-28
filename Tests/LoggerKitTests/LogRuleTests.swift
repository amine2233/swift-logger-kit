import XCTest
@testable import LoggerKit

// MARK: - LogRuleNoVerbose

final class LogRuleNoVerboseTests: XCTestCase {
    private let rule = LogRuleNoVerbose()

    func test_denies_trace() {
        XCTAssertEqual(rule.evaluate(entry(.trace)), .deny)
    }

    func test_denies_debug() {
        XCTAssertEqual(rule.evaluate(entry(.debug)), .deny)
    }

    func test_allows_info() {
        XCTAssertEqual(rule.evaluate(entry(.info)), .allow)
    }

    func test_allows_notice() {
        XCTAssertEqual(rule.evaluate(entry(.notice)), .allow)
    }

    func test_allows_warning() {
        XCTAssertEqual(rule.evaluate(entry(.warning)), .allow)
    }

    func test_allows_error() {
        XCTAssertEqual(rule.evaluate(entry(.error)), .allow)
    }

    func test_allows_critical() {
        XCTAssertEqual(rule.evaluate(entry(.critical)), .allow)
    }

    // MARK: - Factory

    func test_factory_returnsEquivalentRule() {
        let factoryRule = LoggerFactory.noVerboseLogRule()
        for level in LogLevel.allCases {
            XCTAssertEqual(
                factoryRule.evaluate(entry(level)),
                rule.evaluate(entry(level)),
                "factory rule should behave identically for level \(level)"
            )
        }
    }
}

// MARK: - LogRuleLevel

final class LogRuleLevelTests: XCTestCase {
    // MARK: - Single-level range

    func test_singleLevel_allowsExactMatch() {
        let rule = LogRuleLevel(.error ... .error)
        XCTAssertEqual(rule.evaluate(entry(.error)), .allow)
    }

    func test_singleLevel_deniesOutside() {
        let rule = LogRuleLevel(.error ... .error)
        for level in LogLevel.allCases where level != .error {
            XCTAssertEqual(
                rule.evaluate(entry(level)), .deny,
                "level \(level) should be denied"
            )
        }
    }

    // MARK: - Multi-level range

    func test_range_allowsLowerBound() {
        let rule = LogRuleLevel(.info ... .error)
        XCTAssertEqual(rule.evaluate(entry(.info)), .allow)
    }

    func test_range_allowsUpperBound() {
        let rule = LogRuleLevel(.info ... .error)
        XCTAssertEqual(rule.evaluate(entry(.error)), .allow)
    }

    func test_range_allowsMiddleValues() {
        let rule = LogRuleLevel(.info ... .error)
        XCTAssertEqual(rule.evaluate(entry(.notice)), .allow)
        XCTAssertEqual(rule.evaluate(entry(.warning)), .allow)
    }

    func test_range_deniesLevelBelowLowerBound() {
        let rule = LogRuleLevel(.info ... .error)
        XCTAssertEqual(rule.evaluate(entry(.trace)), .deny)
        XCTAssertEqual(rule.evaluate(entry(.debug)), .deny)
    }

    func test_range_deniesLevelAboveUpperBound() {
        let rule = LogRuleLevel(.info ... .error)
        XCTAssertEqual(rule.evaluate(entry(.critical)), .deny)
    }

    // MARK: - Full range (no filtering)

    func test_fullRange_allowsAllLevels() {
        let rule = LogRuleLevel(.trace ... .critical)
        for level in LogLevel.allCases {
            XCTAssertEqual(
                rule.evaluate(entry(level)), .allow,
                "full range should allow \(level)"
            )
        }
    }

    // MARK: - Factory

    func test_factory_returnsEquivalentRule() {
        let range: ClosedRange<LogLevel> = .warning ... .critical
        let factoryRule = LoggerFactory.levelLogRule(range)
        let directRule = LogRuleLevel(range)
        for level in LogLevel.allCases {
            XCTAssertEqual(
                factoryRule.evaluate(entry(level)),
                directRule.evaluate(entry(level)),
                "factory rule should behave identically for level \(level)"
            )
        }
    }
}

// MARK: - LogRuleLabel

final class LogRuleLabelTests: XCTestCase {
    // MARK: - Basic predicate results

    func test_allowsWhenPredicateReturnsTrue() {
        let rule = LogRuleLabel { _ in true }
        XCTAssertEqual(rule.evaluate(entry(label: "anything")), .allow)
    }

    func test_deniesWhenPredicateReturnsFalse() {
        let rule = LogRuleLabel { _ in false }
        XCTAssertEqual(rule.evaluate(entry(label: "anything")), .deny)
    }

    // MARK: - Common predicate patterns

    func test_exactMatch_allowsMatchingLabel() {
        let rule = LogRuleLabel { $0 == "PaymentService" }
        XCTAssertEqual(rule.evaluate(entry(label: "PaymentService")), .allow)
    }

    func test_exactMatch_deniesNonMatchingLabel() {
        let rule = LogRuleLabel { $0 == "PaymentService" }
        XCTAssertEqual(rule.evaluate(entry(label: "CartService")), .deny)
        XCTAssertEqual(rule.evaluate(entry(label: "paymentservice")), .deny)
        XCTAssertEqual(rule.evaluate(entry(label: "")), .deny)
    }

    func test_hasPrefix_allowsMatchingLabel() {
        let rule = LogRuleLabel { $0.hasPrefix("Auth") }
        XCTAssertEqual(rule.evaluate(entry(label: "AuthService")), .allow)
        XCTAssertEqual(rule.evaluate(entry(label: "AuthModule")), .allow)
        XCTAssertEqual(rule.evaluate(entry(label: "Auth")), .allow)
    }

    func test_hasPrefix_deniesNonMatchingLabel() {
        let rule = LogRuleLabel { $0.hasPrefix("Auth") }
        XCTAssertEqual(rule.evaluate(entry(label: "UserAuth")), .deny)
        XCTAssertEqual(rule.evaluate(entry(label: "auth")), .deny)
    }

    func test_contains_allowsMatchingLabel() {
        let rule = LogRuleLabel { $0.contains("Network") }
        XCTAssertEqual(rule.evaluate(entry(label: "NetworkService")), .allow)
        XCTAssertEqual(rule.evaluate(entry(label: "AppNetwork")), .allow)
        XCTAssertEqual(rule.evaluate(entry(label: "Network")), .allow)
    }

    func test_contains_deniesNonMatchingLabel() {
        let rule = LogRuleLabel { $0.contains("Network") }
        XCTAssertEqual(rule.evaluate(entry(label: "Database")), .deny)
    }

    func test_emptyLabel_allowedByEmptyStringPredicate() {
        let rule = LogRuleLabel { $0.isEmpty }
        XCTAssertEqual(rule.evaluate(entry(label: "")), .allow)
        XCTAssertEqual(rule.evaluate(entry(label: "something")), .deny)
    }

    // MARK: - Factory

    func test_factory_returnsEquivalentRule() {
        let factoryRule = LoggerFactory.labelLogRule { $0.hasPrefix("API") }
        let directRule = LogRuleLabel { $0.hasPrefix("API") }
        let labels = ["APIService", "AuthService", "APIv2", ""]
        for label in labels {
            XCTAssertEqual(
                factoryRule.evaluate(entry(label: label)),
                directRule.evaluate(entry(label: label)),
                "factory rule should behave identically for label '\(label)'"
            )
        }
    }
}

// MARK: - Rule composition via shouldLog

#if canImport(Darwin)
final class LogRuleCompositionTests: XCTestCase {
    func test_firstDenyStopsEvaluation() {
        // First rule denies; second rule would allow — result must be deny
        let dest = LoggerDestinationMock(rules: [
            LogRuleNoVerbose(),
            LogRuleLabel { _ in true }
        ])
        dest.log(entry(.debug, label: "anything"))
        XCTAssertTrue(dest.entries.isEmpty, "debug blocked by NoVerbose regardless of label rule")
    }

    func test_allRulesMustAllowForEntryToPass() {
        let dest = LoggerDestinationMock(rules: [
            LogRuleNoVerbose(),
            LogRuleLabel { $0 == "Auth" }
        ])
        dest.log(entry(.info, label: "Cart")) // denied by label rule
        dest.log(entry(.debug, label: "Auth")) // denied by NoVerbose
        dest.log(entry(.info, label: "Auth")) // passes both rules

        XCTAssertEqual(dest.entries.count, 1)
        XCTAssertEqual(dest.entries.first?.label, "Auth")
    }

    func test_noRules_allowsAllPassingMinimumLevel() {
        let dest = LoggerDestinationMock(minimumLevel: .info, rules: [])
        for level in LogLevel.allCases {
            dest.log(entry(level, label: "t"))
        }
        // Only levels >= .info pass the minimumLevel gate
        let expected = LogLevel.allCases.count(where: { $0 >= .info })
        XCTAssertEqual(dest.entries.count, expected)
    }

    func test_levelAndLabelRulesCombined() {
        let dest = LoggerDestinationMock(rules: [
            LogRuleLevel(.warning ... .error),
            LogRuleLabel { $0 == "Security" }
        ])

        dest.log(entry(.warning, label: "Security")) // passes both
        dest.log(entry(.error, label: "Security")) // passes both
        dest.log(entry(.info, label: "Security")) // denied by level rule
        dest.log(entry(.warning, label: "Network")) // denied by label rule
        dest.log(entry(.critical, label: "Security")) // denied by level rule (above upper bound)

        XCTAssertEqual(dest.entries.count, 2)
    }
}
#endif

// MARK: - Helpers

extension LogLevel {
    fileprivate static var allCases: [LogLevel] {
        [.trace, .debug, .info, .notice, .warning, .error, .critical]
    }
}

private func entry(_ level: LogLevel, label: String = "test") -> LogEntry {
    LogEntry(level: level, message: "\(level)", label: label)
}

private func entry(label: String) -> LogEntry {
    LogEntry(level: .info, message: "msg", label: label)
}
