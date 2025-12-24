# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased] - 2025-12-24

### Added
- **Side-by-Side Diff View**: Full implementation with intelligent modification detection, synchronized line numbers, and toggle support (Cmd+T).
- **Git Staging**: Stage/unstage files from UI, context menus, and shortcuts (Cmd+S, Cmd+U).
- **Syntax Highlighting**: Support for 30+ languages using `Highlightr`.
- **Theme System**: Comprehensive `Theme.swift` with modern macOS design tokens.
- **Keyboard Shortcuts**: Navigation and actions (Refresh, Stage, Unstage, Toggle View).
- **Testing Infrastructure**: `TestSupport` module, new test targets, and coverage for Domain/Data layers.
- **CI/CD**: GitHub Actions for linting, testing, and PR validation.

### Changed
- Refactored `DiffReviewViewModel` to use background tasks for side-by-side calculation.
- Optimized `SyntaxHighlighter` to use a shared actor for performance.
- Modernized UI with SF Mono font and improved spacing.
- Updated project structure for better separation of concerns (Data/Domain/Presentation tests).

### Fixed
- Memory leak in `DiffReviewView` event monitor.
- Concurrency warnings in `SyntaxHighlighter`.

### Technical
- Implemented `SwiftLint` and `SwiftFormat` configuration.
- Added `Makefile` for developer convenience.
- Strictly adhered to Clean Architecture with new UseCases (`StageFileUseCase`, `UnstageFileUseCase`, `TransformToSideBySideUseCase`).
