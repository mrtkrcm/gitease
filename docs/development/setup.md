# Development Setup

## Prerequisites
- macOS 15.0+
- Xcode 16.0+
- Homebrew

## Tools Installation
Run the setup command:

```bash
make setup
```

This installs:
- SwiftLint
- SwiftFormat
- Pre-commit hooks

## Building and Testing

Build the project:
```bash
make build
```

Run tests:
```bash
make test
```

## Code Style
We use strict linting and formatting.
- Format code: `make format`
- Check linting: `make lint`

## Project Structure
- `Sources/Domain`: Core logic
- `Sources/Data`: Infrastructure
- `Sources/GitEaseApp`: UI
- `Tests/`: Unit tests and TestSupport
