# Usagress

macOS menu bar app that tracks Claude usage limits (session + weekly).

## Requirements

- macOS 14+
- Xcode 15+
- Claude Code signed in, or a Claude OAuth / setup token

## Build & run

```bash
open Usagress/Usagress.xcodeproj
```

In Xcode: select the **Usagress** scheme, then Run (`⌘R`).

The app has no Dock icon. Look for the progress bar in the menu bar.

## Credentials

Usagress resolves Claude credentials in this order:

1. Saved token in Usagress Keychain (when “Prefer saved token” is on)
2. `~/.claude/.credentials.json`
3. Keychain item `Claude Code-credentials`
4. Saved token (fallback)

Paste a token from **Settings** in the menu dropdown if auto-detect fails.

## Display

- Closed menu bar: compact progress + `%` for the higher of session/weekly usage
- Open dropdown: Session and Weekly rows (only when the API returns them), reset countdown, refresh, settings, quit
