# Contributing to GitEase

Thank you for your interest in contributing to GitEase!

## Development Setup

1. Clone the repository:
```bash
git clone https://github.com/yourusername/gitease.git
cd gitease
```

2. Build the project:
```bash
swift build
```

3. Run tests:
```bash
swift test
```

## Architecture Guidelines

GitEase follows Clean Architecture principles:

### Domain Layer
- Pure Swift, zero external dependencies
- All entities must be `Sendable`, `Equatable`, `Hashable`
- Value types only (structs, enums)
- Protocol-based design

### Data Layer
- Use actors for mutable shared state
- Implement domain protocols
- Handle all external dependencies (git, file system)

### Presentation Layer
- Use `@Observable` macro (not `ObservableObject`)
- SwiftUI views should be stateless
- ViewModels manage UI state

## Code Style

- Enable strict concurrency checking
- No force unwraps
- Comprehensive error handling
- Document public APIs
- Write unit tests for business logic

## Pull Request Process

1. Create a feature branch
2. Make your changes
3. Write/update tests
4. Run `swift build` (must compile with zero warnings)
5. Submit PR with clear description

## Questions?

Open an issue or start a discussion!
