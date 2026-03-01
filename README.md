# PACTE

**P**roxy **A**uto-**C**onfig **T**raffic **E**ngine - a macOS SwiftUI application for [Alpaca](https://github.com/vjeantet/alpaca), a local HTTP proxy with PAC and NTLM/Kerberos support.

## Features

- Configure proxy settings (PAC URL, PAC file, direct host)
- Start/stop the proxy with one click
- Real-time JSON log display
- macOS Keychain integration for credentials
- Menu bar integration

## Requirements

- macOS 14+
- [Alpaca](https://github.com/vjeantet/alpaca) Go binary

## Build

See [DEV.md](DEV.md) for development setup instructions.

```bash
export ALPACA_SRC_DIR=~/workspace/github.com/vjeantet/alpaca
make
open build/Release/PACTE.app
```

## License

Apache 2.0
