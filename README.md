# LoggerKit

A composable, [swift-log](https://github.com/apple/swift-log)–backed logging library for Apple platforms and Linux.

You should create a one loger by app or cli.


## Overview

LoggerKit provides a thin, type-safe layer on top of swift-log. Register one or more `LoggerDestination` implementations (console, file, syslog…), bootstrap once at startup, then use standard `Logger` objects everywhere else.

## Packages

| Package | Description | Platforms |
|---|---|---|
| `LoggerKit` | Core library: destinations, rules, formatters | iOS 13+, macOS 11+, Linux |
| `LoggerKitSyslog` | Syslog destination via `CSyslog` | iOS 13+, macOS 11+, Linux |
| `LoggerKitStderr` | Stderr destination via `FileHandle` | iOS 13+, macOS 11+, Linux |

## Installation

### LoggerKit

```swift
// Package.swift
dependencies: [
    .package(
        url: "https://gitlab.com/intech-consulting-app/swift-packages/logger-kit.git",
        from: "1.1.0"
    )
],
targets: [
    .target(name: "App", dependencies: [
        .product(name: "LoggerKit", package: "logger-kit")
    ])
]
```

### LoggerKitSyslog

```swift
// Package.swift
dependencies: [
    .package(
        url: "https://gitlab.com/intech-consulting-app/swift-packages/logging-kit-syslog.git",
        from: "1.1.0"
    )
],
targets: [
    .target(name: "App", dependencies: [
        .product(name: "LoggerKitSyslog", package: "logging-kit-syslog")
    ])
]
```

### LoggerKitStderr

```swift
// Package.swift
dependencies: [
    .package(
        url: "https://gitlab.com/intech-consulting-app/swift-packages/logging-kit-stderr.git",
        from: "1.1.0"
    )
],
targets: [
    .target(name: "App", dependencies: [
        .product(name: "LoggerKitStderr", package: "logging-kit-stderr")
    ])
]
```

## Quick start

### Standard API

```swift
import LoggerKit

// 1. Configure once at startup (AppDelegate, @main, etc.)
let appLogger = AppLoggerDefault.shared
appLogger.addDestination(LoggerFactory.consoleLoggerDestination())
appLogger.addDestination(try LoggerFactory.fileLoggerDestination(fileURL: logsURL))
appLogger.bootstrap()

// 2. Create loggers anywhere
let log = appLogger.logger(for: "MyFeature")
log.info("App started")
log.error("Request failed", metadata: ["code": "503"])
```

### DSL API (LoggingKitWrapper)

The `LoggingKitWrapper` package provides a DSL for a cleaner, more declarative configuration:

```swift
import LoggingKitWrapper

// Configure with DSL syntax
let wrapper = try LoggerWrapperFactory.makeLoggerKit(for: "MyApp") {
    LoggerFactory.consoleLoggerDestination()

    try LoggerFactory.fileLoggerDestination(
        fileURL: logsURL.appendingPathComponent("app.log")
    )

    // Conditional destinations
    if verbose {
        try LoggerFactory.fileLoggerDestination(
            fileURL: logsURL.appendingPathComponent("debug.log"),
            minimumLevel: .trace
        )
    }

    // Platform-specific destinations
    #if canImport(Darwin)
    LoggerFactory.darwinStderrLoggerDestination(minimumLevel: .warning)
    #else
    LoggerFactory.stderrLoggerDestination(minimumLevel: .warning)
    #endif
}

// Use the wrapper for logging
wrapper.info("App started", label: "MyApp")
wrapper.error("Request failed", metadata: ["code": "503"], label: "Network")
```

## Destinations

### Console (stdout)

```swift
let console = LoggerFactory.consoleLoggerDestination(
    id: "console.stdout",     // default
    minimumLevel: .debug,     // default
    rules: []
)
```

### File

```swift
let file = try LoggerFactory.fileLoggerDestination(
    fileURL: URL(fileURLWithPath: "/var/log/app.log"),
    minimumLevel: .debug,     // default
    fileOverride: false        // false = append; true = recreate on launch
)
```

### Syslog — `LoggerKitSyslog`

Writes to the OS syslog daemon on both Darwin and Linux via `CSyslog`.

```swift
import LoggerKitSyslog

appLogger.addDestination(
    LoggerFactory.syslogLoggerDestination(
        minimumLevel: .info   // default
    )
)
```

### Stderr — `LoggerKitStderr`

Cross-platform stderr via `FileHandle.standardError`. Works on Darwin and Linux without a C shim.

```swift
import LoggerKitStderr

appLogger.addDestination(
    LoggerFactory.stderrLoggerDestination(
        minimumLevel: .warning  // default
    )
)
```

## Log rules

Rules are composable filters evaluated **after** the `minimumLevel` check.
They run in order; the first `.deny` drops the entry immediately.

| Rule | Factory method | Behaviour |
|---|---|---|
| `LogRuleNoVerbose` | `noVerboseLogRule()` | Denies `.trace` and `.debug` |
| `LogRuleLevel` | `levelLogRule(_ range:)` | Allows only levels inside a `ClosedRange<LogLevel>` |
| `LogRuleLabel` | `labelLogRule(_ predicate:)` | Allows entries whose label satisfies a predicate |

```swift
// Console: skip trace/debug, restrict to the "Payment" subsystem
let console = LoggerFactory.consoleLoggerDestination(
    rules: [
        LoggerFactory.noVerboseLogRule(),
        LoggerFactory.labelLogRule { $0.hasPrefix("Payment") }
    ]
)

// File: capture errors and criticals only
let file = try LoggerFactory.fileLoggerDestination(
    fileURL: logsURL,
    rules: [LoggerFactory.levelLogRule(.error ... .critical)]
)
```

## Custom destination

Implement `LoggerDestination` to add your own backend (remote, analytics, etc.).
Create a new Swift package, implement the protocol, and expose it via a `LoggerFactory` extension.

```swift
// In your new package
import LoggerKit

final class RemoteDestination: LoggerDestination, @unchecked Sendable {
    let id = "remote"
    let minimumLevel: LogLevel = .warning
    let rules: [any LogRule] = []

    func log(_ entry: LogEntry) {
        guard shouldLog(entry) else { return }
        // forward entry to your backend…
    }
}

public extension LoggerFactory {
    static func remoteDestination() -> any LoggerDestination {
        RemoteDestination()
    }
}
```

## Testing

`LoggerDestinationMock` is bundled with `LoggerKit` for use in unit tests.

```swift
import LoggerKit

let mock = LoggerDestinationMock()
appLogger.addDestination(mock)

// … trigger production code …

XCTAssertEqual(mock.entries.count, 1)
XCTAssertTrue(mock.contains(level: .error, message: "timeout"))
XCTAssertEqual(mock.entries(at: .error).count, 1)

mock.reset() // clear between tests
```

## Log usage guidelines

Use log levels as a scale of severity and intent. Here is a simple rule-of-thumb you can apply almost everywhere:

### Core rule

- **TRACE**
  Use for extremely detailed, step-by-step flow: function entry/exit, loops, variable changes inside hot paths.
  Example: `log.trace("Entering calculatePrice, input={}", input);`
  Only enable when actively diagnosing something very specific; it’s usually too noisy.

- **DEBUG**
  Use for diagnostic details useful to developers or ops when something goes wrong, but not needed all the time.
  Example: internal decisions, cache hits/misses, constructed SQL, external API request/response (possibly truncated).
  If you’re asking “what happened just before this bug?”, it probably belongs at **debug**.

- **INFO**
  Use for high-level, normal application events that you always want in production logs.
  Example: application start/stop, successful scheduled job run, user signed up, configuration loaded, external service connected.
  If it’s useful as a **timeline** of healthy system behavior, it’s **info**.

- **WARN(ING)**
  Use when something is unexpected or undesirable, but the system can still continue reasonably.
  Examples:
    - Fallback to default config because a file is missing.
    - Retrying a failed request to an external service.
    - An API is slow, but still returns a result.
  If you’d tell an on-call: “keep an eye on this, but not an emergency yet”, it’s **warning**.

- **ERROR**
  Use when something failed and an operation could not be completed as intended.
  Examples:
    - Unhandled exception when processing a request.
    - Database write failed permanently.
    - Message could not be processed and is sent to a dead-letter queue.
  If a user request or business operation is broken, it’s **error**.

- **FATAL** (or CRITICAL), if your framework has it
  Use when the application (or a major part of it) cannot continue running.
  Examples:
    - Cannot start because DB is unreachable at startup.
    - Configuration is invalid and prevents boot.
  If the process will exit or should exit, it’s **fatal**.

### Quick decision checklist

When you write a log line, ask:

1. Does this mean we must stop the current operation?
   - Yes → **ERROR**.
   - And the whole app cannot continue → **FATAL**.

2. Operation can continue, but something is off or degraded?
   - Yes → **WARN**.

3. Everything is fine; do I want this in normal production logs?
   - Yes → **INFO**.

4. Only needed when debugging or investigating issues?
   - Yes → **DEBUG**.

5. Only needed for super-deep analysis of control flow or performance?
   - Yes → **TRACE**.

### Practical advice

- In production, typical level is: show **INFO** and above; temporarily enable **DEBUG** (or **TRACE**) for specific components when investigating.
- Don’t log the same exception as **error** multiple times up the call stack; log it once at the boundary that can actually act on it.
- Keep messages clear and structured (include IDs, key parameters, and outcomes) so logs are searchable and useful.

If you tell me which language/framework you’re using (e.g., Java + SLF4J, .NET, Node, Python), I can adapt this into a concrete style guide you can paste into your project.
