# Usagress

macOS menu bar app that tracks **Claude** and **Codex** usage limits (session + weekly).

## Download (prebuilt)

When a GitHub Release exists, download from the [Releases](../../releases) page:

- **`Usagress-*.dmg`** (recommended) — open, drag `Usagress` into Applications
- **`Usagress-*.zip`** — unzip, move `Usagress.app` into Applications

Release builds are **universal** (`arm64` + `x86_64`) so they run on Apple Silicon and Intel Macs.

### First open on macOS (important)

Current builds are **ad-hoc signed** and **not notarized** (no Apple Developer ID yet).

If macOS says the app can’t be opened / unidentified developer:

1. **Right-click** `Usagress.app` → **Open**
2. Click **Open** again in the dialog

Or: **System Settings → Privacy & Security** → allow the blocked app.

People who only double-click may get stuck here until they use Right-click → Open once.

### Before usage appears

Usagress does not log you in by itself. You need at least one of:

- **Claude Code** signed in (or a pasted Claude OAuth / setup token in Settings)
- **Codex CLI** signed in via `codex login` (reads `~/.codex/auth.json`), or a pasted Codex token in Settings

The app has no Dock icon. Look for the compact progress item in the **menu bar**.

## Requirements

- macOS 14+
- For building from source: Xcode 15+

## Build a release ZIP / DMG locally

```bash
chmod +x scripts/build-release.sh
./scripts/build-release.sh
```

Outputs land in `dist/`:

- `Usagress.app`
- `Usagress-<version>.zip`
- `Usagress-<version>.dmg`

Optional version override:

```bash
VERSION=1.0.0 ./scripts/build-release.sh
```

## Publish on GitHub

1. Commit and push your changes
2. Create and push a version tag:

```bash
git tag v1.0.0
git push origin v1.0.0
```

3. GitHub Actions (`.github/workflows/release.yml`) builds on `macos-14` and attaches ZIP + DMG to the Release

You can also run the workflow manually (**Actions → Release → Run workflow**) to produce artifacts without creating a tag (no GitHub Release page in that case).

## Build & run from Xcode

```bash
open Usagress/Usagress.xcodeproj
```

Select the **Usagress** scheme, then Run (`⌘R`).

## Credentials

### Claude

Resolved in this order:

1. Saved token in Usagress Keychain (when “Prefer saved Claude token” is on)
2. `~/.claude/.credentials.json`
3. Keychain item `Claude Code-credentials`
4. Saved token (fallback)

### Codex

Resolved in this order:

1. Saved token in Usagress Keychain (when “Prefer saved Codex token” is on)
2. `~/.codex/auth.json` from Codex CLI login
3. Saved token (fallback)

Paste tokens in **Settings** inside the menu dropdown if auto-detect fails.

## Display

- Closed menu bar: provider label (`Claude` / `Codex`) + compact progress + `%` (Claude session first, else Codex)
- Open dropdown: Claude and Codex sections with Session / Weekly rows, status badges, refresh, settings, quit

## Limits of this distribution

- Not an App Store build
- Not Developer ID signed / notarized yet — Gatekeeper friction is expected
- Claude / Codex usage endpoints can change; Codex uses an unofficial ChatGPT usage API
