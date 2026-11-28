# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

`LoggerKit` is a Swift Package Manager library (Swift tools version 6.0). It provides logging utilities for Swift applications on Apple platforms and Linux.

## Architecture

* Platforms: iOS 15+, macOS 12+, Linux (Swift 6.0+)
* DI: No other external dependencies then (`swift-log`), designed for easy integration with any DI framework. It uses Factory pattern with `enum LoggerFactory` inside `LoggerKit.swift`.
* Testing: XCTest-based unit tests with code coverage reporting. Each part of the codebase should have corresponding tests.
* Documentation: DocC comments in source code, keep it short and clear, add examples where appropriate.
* Dependency Inversion: Use dependency inversion to create a new `LoggerDestination` implementation inside a new package.

### New LoggerDestination Implementation

1. Create a new Swift package for the `LoggerDestination` implementation.
2. Implement the `LoggerDestination` protocol defined in `LoggerKit`.
3. Write unit tests for the new `LoggerDestination` implementation.
4. Ensure the new implementation is compatible with all supported platforms (iOS, macOS, Linux).
5. Document the new `LoggerDestination` implementation with DocC comments.
6. The new `LoggerDestinationXxx` should be internal to the new package and not exposed publicly. Only the factory method in `LoggerFactory` should be public.
7. Extend the `LoggerFactory` to include a method for creating instances of the new `LoggerDestination`.

## Toolchain Setup

This project uses **mise** to install tools and run tasks. `mise.toml` is the single source of truth for local
commands and for CI ([amine2233/ci-shared](https://github.com/amine2233/ci-shared) only runs `mise run <task>`).

```sh
mise install  # Install executor and assay
```

* `assay` formats and lints the code
* `executor` runs coverage, DocC, PR title checks and semantic-release

## Common Commands

```sh
mise run build                 # swift build
mise run test                  # swift test (macOS and Linux)
mise run test-coverage         # Tests with coverage report (macOS)
mise run test-ios              # Tests on an iPhone simulator
mise run build-platforms       # Build for iOS, tvOS, watchOS, visionOS and macOS
mise run format                # Format Swift source files
mise run check_format          # Format then assert no git diff
mise run lint                  # check_code + check_documentation on ./Sources
mise run build_documentations  # Build DocC documentation into ./public
mise run release --dry-run     # Preview the next semantic release
```

Run tests directly:

```sh
swift test
swift test --filter LoggerKitTests/${FileName}  # Run specific test file
docker run --rm -v "$PWD:/src" -w /src swift:6.0 swift test  # Linux
```

## Code Style

* `mise run format` to format code with `SwiftFormat`
* `mise run check_documentation` to check that all public API has DocC comments.
* `mise run check_code` to lint code with `SwiftLint` (rules in `.swiftlint.yml`).
* `mise run markdown-lint`: Markdown files should not exceed 190 characters per line and should be under 500 lines.
* `mise run markdown-lint-fix` to automatically fix markdown linting issues.

## Environment

Local secrets go in `.env.local` (git-ignored, loaded by `mise.toml`).

## New Code Checklist

* Create a new branch from `main` with the naming convention `${feature/chore/fix/docs}/description`.
* Implement the feature with proper documentation and tests.
* When you finish the implementation run `mise run lint` to ensure code quality and documentation standards are met.
* When you finish the implementation, run `mise run test` and the Linux Docker test to ensure tests pass in both local and Linux environments.
* Ensure all tests pass and code is formatted before creating a commit.

### Git & PRs

* Never mention AI co-authoring in commits or PRs
* Branch naming: `feature/description` for new features.
* Commits should be concise and explain "why" not "what"
