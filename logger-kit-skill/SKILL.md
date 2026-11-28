---
name: logger-kit
description: Help me add structured, secure, and efficient logging to swift code using the standard logging module.
tags:
  - logging
  - observability
  - swift
  - best-practices
---

# LoggerKit Skill

You are assisting with logging and observability in Swift applications.

You should create a one loger by app or cli it's why we use a singleton.

## Usage Principles

General principles:

- Use structured logging.
- Use clear log levels: `.debug`, `.info`, `.warning`, `.error`, `.critical`, `.trace`, `.notice`.
- Include enough context (request_id, user_id, trace_id, message) to debug issues using metadata.
- Never log secrets or sensitive PII (passwords, tokens, API keys, etc.).
- Keep production logging mostly at `.info`/`.warning`/`.error`; reserve `.debug` for local dev.

When the user asks for implementing logging, do the following:

1. Assess the context
   - Identify language (here: Swift) and framework if obvious (CLI, Application, Module, etc.).
   - Check whether there is an existing logger configuration; reuse it when possible.

2. Add or improve logger setup
   - If no logging exists, create a module-level logger:

    ```swift
    import LoggerKit
    #if canImport(LoggerKitSyslog)
    import LoggerKitSyslog
    #endif
    #if canImport(LoggerKitStderr)
    import LoggerKitStderr
    #endif

    #if os(iOS)
    let logsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("logs.log")
    #elseif os(macOS) // For macOS, we can use the Library directory for cli use current directory
    let logsURL = FileManager.default.urls(for: .currentDirectory, in: .userDomainMask)[0].appendingPathComponent("logs.log")
    #elseif os(Linux) // For Linux, we can use /var/log or current directory if permissions are an issue
    let logsURL = URL(fileURLWithPath: "/var/log/myapp.log")
    #else
    let logsURL = URL(fileURLWithPath: "/var/log/myapp.log")
    #endif

    let appLogger = AppLoggerDefault.shared
    appLogger.addDestination(LoggerFactory.consoleLoggerDestination())
    appLogger.addDestination(try LoggerFactory.fileLoggerDestination(fileURL: logsURL))
    #if canImport(LoggerKitSyslog)
    appLogger.addDestination(try LoggerFactory.syslogLoggerDestination())
    #endif
    #if canImport(LoggerKitStderr)
    appLogger.addDestination(try LoggerFactory.stderrLoggerDestination())
    #endif
    appLogger.bootstrap()
    ```

   - Prefer logging to console/file for application, cli, module logging
   - Prefer logging to stderr/syslog for application, cli, so that external systems (ELK, Loki, Datadog) can collect logs
   - Use a consistent logger name per service or module.

3. Use contextual logging
   - When there is a concept of request or job, add contextual fields:
     - request_id
     - user_id (only if non-sensitive, or properly redacted)
     - trace_id / span_id if distributed tracing is in use.
   - In simple examples, show how to pass context explicitly:

    ```swift
    let log = appLogger.logger(for: "MyFeature")
    log.info("User logged in", metadata: ["user_id": user.id, "request_id": request.id])
    ```

4. Log at key points only
   - Entry and exit of important functions (controller/handler, main workflows).
   - External calls (databases, HTTP services), including duration and status.
   - Validation failures, exceptions, and retries.
   - State transitions for long-running processes (queued, started, completed, failed).

5. Handle errors correctly
   - For unexpected exceptions, log with stack trace:

    ```swift
     do {
         try processJob(job)
     } catch {
         log.critical("Failed to process job", metadata: ["job_id": job.id, "error": "\(error)"])
         throw error
     }
     ```

   - Avoid logging the same error many times along the call stack.

6. Protect sensitive data
   - Do NOT log:
     - Passwords, auth tokens, API keys, private keys, credit card numbers,
       or any sensitive personal identifiers.
   - When a field is needed for debugging, redact or hash it:

    ```swift
    let safeEmail = redactEmail(user.email)
    log.info("User login", metadata: ["user_email": safeEmail])
    ```

7. Keep logs performant
   - Avoid heavy string interpolation for DEBUG logs that may be disabled:

    ```swift
    log.debug("User details: \(user.toDictionary())")
    ```

   - In high-throughput code paths, reduce log volume or use sampling:

     ```swift
     if arc4random_uniform(10) == 0 {
         log.info("Sampled event", metadata: ["event": event_id])
     }
     ```

8. Example transformation

   When the user gives you Swift code without logging, add logging like this:

   Input (no logging):

   ```swift
   func fetchUser(user_id: String) throws -> User {
       user = db.get_user(user_id)
       if user == nil {
            log.error("User not found", metadata: ["user_id": user_id])
            throw NSError(domain: "com.myapp", code: 404, userInfo: [NSLocalizedDescriptionKey: "User not found"])
       }
       return user

  }

  ```

## How take the decison to use a specific log level?

se log levels as a scale of severity and intent. Here is a simple rule-of-thumb you can apply almost everywhere:

### Core rule

- **TRACE**
  Use for extremely detailed, step-by-step flow: function entry/exit, loops, variable changes inside hot paths.
  Example: `log.trace("Entering calculatePrice")`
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

- **CRITICAL** (or FATAL), if your framework has it
  Use when the application (or a major part of it) cannot continue running.
  Examples:
    - Cannot start because DB is unreachable at startup.
    - Configuration is invalid and prevents boot.
  If the process will exit or should exit, it’s **critical**.

### Quick decision checklist

When you write a log line, ask:

1. Does this mean we must stop the current operation?
   - Yes → **ERROR**.
   - And the whole app cannot continue → **CRITICAL**.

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

## Usage Rules

- `LogRuleNoVerbose` - Avoid verbose logging in production code. Use `.debug` or `.trace` for detailed logs that are only enabled during development or troubleshooting.

```swift
    appLogger.addDestination(LoggerFactory.consoleLoggerDestination(rules: [
        LoggerFactory.noVerboseLogRule()
    ]))
```

- `LogRuleLevel` - Use appropriate log levels based on the severity and importance of the message. For example, use `.info` for general events, `.warning` for recoverable issues, and `.error` for critical failures.

```swift
    appLogger.addDestination(LoggerFactory.consoleLoggerDestination(rules: [
        LoggerFactory.levelLogRule()
    ]))
```

- `LogRuleLabel` - Include relevant labels and metadata in log messages to provide context. This can include user IDs, request IDs, or any other information that helps with debugging and monitoring.

```swift
    appLogger.addDestination(LoggerFactory.consoleLoggerDestination(rules: [
        LoggerFactory.labelLogRule()
    ]))
```

- Create a new `LogRule` by implementing the `LogRule` protocol for any specific logging best practice that is relevant to the project or framework being used.

## Example of Adding a New LoggerDestination Implementation

When the user asks to add a new `LoggerDestination` implementation, follow these steps:

1. Create a new Swift package for the `LoggerDestination` implementation.
2. Implement the `LoggerDestination` protocol defined in `LoggerKit`.
3. Write unit tests for the new `LoggerDestination` implementation.
4. Ensure the new implementation is compatible with all supported platforms (iOS, macOS, Linux).
5. Document the new `LoggerDestination` implementation with DocC comments.
6. The new `LoggerDestinationXxx` should be internal to the new package and not exposed publicly. Only the factory method in `LoggerFactory` should be public.
7. Extend the `LoggerFactory` to include a method for creating instances of the new `LoggerDestination`.

## Example for adding a new LogRule Implementation

When the user asks to add a new `LogRule` implementation, follow these steps:

1. Create a new Swift package for the `LogRule` implementation.
2. Implement the `LogRule` protocol defined in `LoggerKit`.
3. Write unit tests for the new `LogRule` implementation.
4. Ensure the new implementation is compatible with all supported platforms (iOS, macOS, Linux).
5. Document the new `LogRule` implementation with DocC comments.
6. The new `LogRuleXxx` should be internal to the new package and not exposed publicly. Only the factory method in `LoggerFactory` should be public.
7. Extend the `LoggerFactory` to include a method for creating instances of the new `LogRule`.

## implementing a LoggerKitWrapper inside the app or library project

When the user asks to implement a `LoggerKitWrapper` inside their app or library project, follow these steps:

```swift
let wrapper = try LoggerWrapperFactory.makeLoggerKit(for: "MyApp") {
    LoggerFactory.consoleLoggerDestination()
    LoggerFactory.stderrLoggerDestination(minimumLevel: .warning)

    if verbose {
        try LoggerFactory.fileLoggerDestination(
            fileURL: logsURL.appendingPathComponent("debug.log")
        )
    }

    try LoggerFactory.fileLoggerDestination(
        fileURL: logsURL.appendingPathComponent("app.log")
    )
}
```

Or use the user DependencyInjection framework to inject the wrapper as a dependency in the app or library project.

### Usage of the wrapper for logging

```swift
final class MyService {
    private let log: LoggerWrapper

    init(log: LoggerWrapper) {
        self.log = log
    }

    func doSomething() {
        log.info("Doing something", label: "MyService")
    }
}
```

or use the system of dependency injection to inject the wrapper in the service or module where you want to use it.

## Usage of `.debug`, `.info`, `.warning`, `.notice`, `.critical`, `.fatal` and `.error` for logging in the app or library project

```swift
log.debug("This is a debug message", label: "MyService")
log.info("This is an info message", metadata: ["service": "MyService"])
log.warning("This is a warning message", label: "MyService")
log.notice("This is a notice message", metadata: ["service": "MyService"], label: "MyService")
log.error("This is an error message", label: "MyService")
log.critical("This is a critical message", label: "MyService")
log.fatal("This is a fatal message", label: "MyService")
```

follow the rules for using the appropriate log level based on the severity and importance of the message.

Use the logger on each important event in the app or library project, such as user actions, network requests, database operations, and error handling, UseCases, Reducers.
Make sure to include relevant metadata and labels to provide context for the logs.
