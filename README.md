# GitEase - Native macOS Code Review App

## Overview
GitEase is a native macOS application for one-command code reviews with a beautiful GUI.

## Features
- 🚀 One command: `gitease .` launches native GUI
- 📁 Collapsible file tree with status icons
- 🎨 Syntax-highlighted side-by-side diffs
- 🔍 Real-time search and filtering
- 📊 Statistics and branch comparison
- ⚡ Built with Swift 6.0 strict concurrency
- 🏗️ Clean Architecture pattern

## Quick Start
```bash
# In any git repository
gitease .
```

## Architecture
- **Domain Layer**: Pure Swift, zero dependencies
- **Data Layer**: Git integration, diff parsing
- **Presentation Layer**: SwiftUI with @Observable
- **CLI**: Command line interface

## Tech Stack
- Swift 6.0 with strict concurrency
- SwiftUI for native macOS UI
- Actors for thread safety
- Protocol-oriented design
- Clean Architecture
