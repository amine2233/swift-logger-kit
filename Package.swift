// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "logger-kit",
    platforms: [.iOS(.v13), .macOS(.v11), .tvOS(.v13), .watchOS(.v9)],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other
        // packages.
        .library(
            name: "LoggerKit",
            targets: ["LoggerKit"]
        ),
        .library(
            name: "LoggerKitSyslog",
            targets: ["LoggerKitSyslog"]
        ),
        .library(
            name: "LoggerKitStderr",
            targets: ["LoggerKitStderr"]
        ),
        .library(
            name: "LoggingKitWrapper",
            targets: ["LoggingKitWrapper"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/apple/swift-log.git",
            from: "1.6.0"
        )
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "LoggerKit",
            dependencies: [
                .product(name: "Logging", package: "swift-log")
            ]
        ),
        .testTarget(
            name: "LoggerKitTests",
            dependencies: ["LoggerKit"]
        ),
        .systemLibrary(name: "CSyslog"),
        .target(
            name: "LoggerKitSyslog",
            dependencies: [
                .target(name: "LoggerKit"),
                .target(name: "CSyslog"),
                .product(name: "Logging", package: "swift-log")
            ]
        ),
        .testTarget(
            name: "LoggerKitSyslogTests",
            dependencies: [
                .target(name: "LoggerKitSyslog"),
                .product(name: "Logging", package: "swift-log")
            ]
        ),

        // MARK: - Stderr

        .target(
            name: "LoggerKitStderr",
            dependencies: [
                .target(name: "LoggerKit")
            ]
        ),
        .testTarget(
            name: "LoggerKitStderrTests",
            dependencies: [
                .target(name: "LoggerKitStderr"),
                .target(name: "LoggerKit")
            ]
        ),

        // MARK: - LoggingKitWrapper

        .target(
            name: "LoggingKitWrapper",
            dependencies: [
                .target(name: "LoggerKit"),
                .target(name: "LoggerKitStderr"),
                .target(name: "LoggerKitSyslog"),
                .product(name: "Logging", package: "swift-log")
            ]
        ),
        .testTarget(
            name: "LoggerKitWrapperTests",
            dependencies: [
                .target(name: "LoggingKitWrapper"),
                .target(name: "LoggerKit")
            ],
            path: "Tests/LoggerKitWrapper"
        )
    ]
)
