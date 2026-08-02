# Usagress

macOS menu bar app that tracks **Claude** and **Codex** usage limits (session + weekly).

## Download (prebuilt)

Get the app from [Releases](../../releases) — download the **DMG or ZIP**, not “Source code”.

- **`Usagress-*.dmg`** (recommended) — open the disk image, drag `Usagress` into **Applications**
- **`Usagress-*.zip`** — unzip, move `Usagress.app` into **Applications**

Prefer the larger **universal** build (`arm64` + `x86_64`, often ~500KB+ DMG). Smaller arm64-only builds will not open on Intel Macs.

The app has **no Dock icon**. After it launches, look in the **menu bar** for `Claude` / `Codex` + progress + `%`.

---

## First open on macOS (required for downloads)

Usagress is **not notarized** by Apple yet (no Apple Developer ID signing).  
macOS therefore blocks apps **downloaded from the internet** the first time. This is normal Gatekeeper behavior, not a broken build.

You will often see:

> Apple could not verify “Usagress.app” is free of malware…

**Double-click alone is often not enough.** Use one of the methods below once; after that, opening the app is normal.

### Method 1 — Right-click → Open

1. Open **Finder → Applications**
2. **Control-click** (or right-click) **Usagress**
3. Choose **Open**
4. In the dialog, click **Open** again

### Method 2 — System Settings (common on macOS Sonoma / Sequoia)

1. Try to open Usagress once, then dismiss the warning
2. Open **System Settings → Privacy & Security**
3. Scroll to the **Security** section
4. Find a message that Usagress was blocked → click **Open Anyway**
5. Confirm **Open Anyway** (enter your Mac password if asked)
6. Open Usagress again

### Method 3 — Terminal (if 1 and 2 still fail)

```bash
xattr -dr com.apple.quarantine /Applications/Usagress.app
open /Applications/Usagress.app
```

### Why local `dist/` can work but GitHub download does not

- Files built on your Mac usually are **not** quarantined the same way
- Files downloaded from GitHub **are** quarantined → Gatekeeper warning appears
- Until the app is **Developer ID signed + notarized**, every download user needs a first-open step like above

---

## Hướng dẫn mở lần đầu (tiếng Việt)

Usagress **chưa được Apple notarize**. Khi tải từ GitHub, macOS thường hiện:

> Apple could not verify “Usagress.app” is free of malware…

Cách xử lý (chỉ cần làm **một lần**):

1. Vào **Applications** → **chuột phải** vào Usagress → **Open** → bấm **Open** lần nữa  
2. Hoặc: thử mở app → **Cài đặt hệ thống → Quyền riêng tư & Bảo mật** → **Mở anyway / Open Anyway**  
3. Hoặc chạy Terminal:

```bash
xattr -dr com.apple.quarantine /Applications/Usagress.app
open /Applications/Usagress.app
```

Lưu ý: tải file **`.dmg` / `.zip`**, không tải **Source code**. Máy Intel cần bản **universal** (không dùng bản chỉ `arm64`).

---

## Before usage appears

Usagress does not log you in by itself. You need at least one of:

- **Claude Code** signed in (or paste a Claude OAuth / setup token in **Settings**)
- **Codex CLI** signed in via `codex login` (`~/.codex/auth.json`), or paste a Codex token in **Settings**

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

Always ship a **universal** binary (`arm64` + `x86_64`). The release script enforces this.

Optional version override:

```bash
VERSION=1.0.0 ./scripts/build-release.sh
```

## Publish on GitHub

1. Commit and push your changes
2. Build locally with `./scripts/build-release.sh` and attach the **universal** DMG/ZIP from `dist/`  
   (or use a tag + Actions **after** confirming CI also produces universal binaries)
3. On the Release page, attach binaries and paste the **First open** instructions above
4. Do **not** leave older arm64-only DMGs on the same release — users will download the wrong file

Create a tag (optional, for Actions):

```bash
git tag v1.0.0
git push origin v1.0.0
```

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
- Not Developer ID signed / notarized — **every internet download needs a first-open Gatekeeper step**
- Claude / Codex usage endpoints can change; Codex uses an unofficial ChatGPT usage API
