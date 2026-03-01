# CLAUDE.md - PACTE (Proxy Auto-Config Traffic Engine)

## Project Overview

PACTE is a macOS SwiftUI application that provides a graphical interface for the [Alpaca](https://github.com/vjeantet/alpaca) local HTTP proxy. It launches the Go binary as a subprocess, translates GUI configuration into CLI flags, and displays parsed JSON logs in real time.

**Platform:** macOS 14+
**Language:** Swift 5 / SwiftUI
**License:** Apache 2.0

## Quick Reference

```bash
# Build (requires ALPACA_SRC_DIR pointing to the alpaca Go repo)
export ALPACA_SRC_DIR=~/workspace/github.com/vjeantet/alpaca
make

# Open in Xcode
open PACTE.xcodeproj

# Clean
make clean
```

## Repository Structure

```
pacte/
├── PACTE.xcodeproj/                # Xcode project
├── PACTE/
│   ├── PACTEApp.swift              # App entry point
│   ├── Assets.xcassets/            # App icons
│   ├── example.pac.txt             # Sample PAC file
│   ├── Models/
│   │   ├── ProxyConfig.swift       # Proxy configuration (Codable)
│   │   └── LogEntry.swift          # JSON log entry (Codable)
│   ├── Services/
│   │   ├── ProxyProcessManager.swift  # Go subprocess management
│   │   ├── ConfigManager.swift     # Local config read/write
│   │   └── KeychainManager.swift   # macOS Keychain access
│   ├── Views/
│   │   ├── ContentView.swift       # TabView (General, Logging, About)
│   │   ├── GeneralTab.swift        # Config form + Start/Stop
│   │   ├── LoggingTab.swift        # Real-time log table
│   │   └── AboutTab.swift          # App info and credits
│   └── ViewModels/
│       └── ProxyViewModel.swift    # Central ObservableObject
├── Makefile
├── DEV.md
├── CLAUDE.md
└── LICENSE
```

## Architecture

The app launches the Alpaca Go binary (`Contents/Resources/alpaca`) as a subprocess with the `--json-logs` flag. Communication is one-way: the Go binary writes structured JSON lines to stdout, which the app parses into `LogEntry` objects for display.

- **Start** - translates ProxyConfig into CLI flags, launches subprocess
- **Stop** - sends SIGTERM to subprocess
- **Config change** - requires Stop + Start

Config is stored in `~/Library/Application Support/PACTE/config.json`.

## Go Binary Dependency

The Go proxy binary is built from the [vjeantet/alpaca](https://github.com/vjeantet/alpaca) repo (a fork of samuong/alpaca with JSON log output and PAC caching).

The Xcode build phase compiles or copies the binary into the app bundle. Set one of these environment variables:

- `ALPACA_SRC_DIR` - path to the local alpaca Go repo (compiles from source)
- `ALPACA_BINARY` - path to a pre-built alpaca binary (copies it)

## Build & Run

### Requirements

- macOS 14+, Xcode 15+
- Go 1.22.3+ (for building from source)
- Clone of `vjeantet/alpaca`

### Xcode

Set `ALPACA_SRC_DIR` in the scheme's environment variables (Product > Scheme > Edit Scheme > Run > Arguments > Environment Variables), then Cmd+R.

### Makefile

```bash
export ALPACA_SRC_DIR=~/workspace/github.com/vjeantet/alpaca
make
open build/Release/PACTE.app
```

## Code Conventions

- Follow standard SwiftUI patterns
- Use `@Observable` / `ObservableObject` for state management
- Keep views thin, business logic in ViewModels/Services

### Commits

- Write clear, descriptive commit messages in plain English
- **Do not** use Conventional Commits prefixes (no `feat:`, `fix:`, `chore:`, etc.)
- Keep commits small and atomic
