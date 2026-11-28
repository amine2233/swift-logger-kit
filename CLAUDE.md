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

This project uses **mise** and **Makefile** to manage tools and **Mint** to run Swift CLI tools.

```sh
make mise_install    # Install mise-managed tools (mint 0.17.5)
make mint_bootstrap  # Bootstrap Mint and install all tools from Mintfile
```

Mint tools in use (via `Mintfile`):

* `executor` wraps swift build, test, linting, formatting, docc
* `gitlab-cli` manages GitLab labels

## Common Commands

```sh
make build           # swift build (via executor)
make test            # Run tests with coverage (executor swift test + coverage report)
make format          # Format Swift source files
make check_format    # Format then assert no git diff (used in CI)
make check_code      # Run code linter on ./Sources
make check_documentation  # Run documentation linter on ./Sources
make build_documentation  # Build DocC documentation for iOS
```

Run tests directly (no mise/Mint required):

```sh
swift test
swift test --filter LoggerKitTests/${FileName}  # Run specific test file
```

Linux/Docker equivalents:

```sh
make test_linux      # swift test directly
make test_docker     # swift test inside swift:latest Docker image
```

## Code Style

* `make format ` to format code with `SwiftFormat`
* `make check_documentation` to lint code to see if all public API has DocC comments using.
* `make check_code` to lint code with `SwiftLint` (currently configured with default rules).
* `mise run tasks.markdown-lint` Markdown files should not exceed 190 characters per line and should under 500 lines.
* `mise run tasks.markdown-lint-fiw` to automatically fix markdown linting issues.


## Environment

Copy `.envrc.dist` to `.envrc` and fill in `GITLAB_API_TOKEN`.

## New Code Checklist

* Create a new branch from `main` with the naming convention `${feature/chore/fix/docs}/description`.
* Implement the feature with proper documentation and tests.
* When you finish the implementation user `make check_code` and `make check_documentation` to ensure code quality and documentation standards are met.
* When you finish the implementation, run `make test` and `make test_docker` to ensure tests pass in both local and Linux environments.
* Ensure all tests pass and code is formatted before creating a commit.

### Git & MR's

* Never mention AI co-authoring in commits or PRs
* Branch naming: `feature/description` for new features.
* Commits should be concise and explain "why" not "what"
