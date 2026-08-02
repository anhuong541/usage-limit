# Usagress

[English README](./README.md)

Ứng dụng **menu bar** trên macOS theo dõi giới hạn usage **Claude** và **Codex** (session + tuần).

## Tải bản dựng sẵn

Vào trang [Releases](../../releases) — tải file **DMG hoặc ZIP**, **không** tải “Source code”.

- **`Usagress-*.dmg`** (khuyên dùng) — mở ổ đĩa, kéo `Usagress` vào **Applications**
- **`Usagress-*.zip`** — giải nén, đưa `Usagress.app` vào **Applications**

Nên chọn bản **universal** (`arm64` + `x86_64`, DMG thường ~500KB trở lên). Bản chỉ `arm64` (nhỏ hơn) **không chạy được trên máy Intel**.

App **không có icon Dock**. Sau khi chạy, nhìn **thanh menu bar** phía trên: `Claude` / `Codex` + thanh tiến trình + `%`.

---

## Mở lần đầu trên macOS (bắt buộc khi tải từ GitHub)

Usagress **chưa được Apple notarize** (chưa ký bằng Apple Developer ID).  
macOS sẽ chặn app **tải từ internet** ở lần mở đầu. Đây là hành vi Gatekeeper bình thường, không phải file hỏng.

Thường gặp thông báo:

> Apple could not verify “Usagress.app” is free of malware…

**Chỉ double-click thường không đủ.** Làm **một trong các cách dưới đây một lần**; lần sau mở bình thường.

### Cách 1 — Chuột phải → Open

1. Mở **Finder → Applications**
2. **Control-click** (hoặc chuột phải) vào **Usagress**
3. Chọn **Open**
4. Trong hộp thoại, bấm **Open** lần nữa

### Cách 2 — Cài đặt hệ thống (hay gặp trên Sonoma / Sequoia)

1. Thử mở Usagress một lần, rồi đóng cảnh báo
2. Vào **Cài đặt hệ thống → Quyền riêng tư & Bảo mật**  
   (*System Settings → Privacy & Security*)
3. Kéo xuống phần **Bảo mật / Security**
4. Thấy dòng Usagress bị chặn → bấm **Open Anyway** (Mở anyway)
5. Xác nhận lại (có thể hỏi mật khẩu Mac)
6. Mở Usagress lại

### Cách 3 — Terminal (nếu cách 1 và 2 vẫn không được)

```bash
xattr -dr com.apple.quarantine /Applications/Usagress.app
open /Applications/Usagress.app
```

### Vì sao file trong `dist/` mở được còn bản tải GitHub thì bị chặn?

- File build trên máy bạn thường **không** bị gắn cờ “tải từ internet” giống bản download
- File tải từ GitHub **bị quarantine** → hiện cảnh báo Gatekeeper
- Chưa **ký Developer ID + notarize** thì **mọi người tải về** đều cần bước mở lần đầu như trên

---

## Trước khi hiện usage

Usagress **không tự đăng nhập** giúp bạn. Cần ít nhất một trong các nguồn:

- Đã đăng nhập **Claude Code** (hoặc dán token Claude OAuth / setup trong **Settings**)
- Đã đăng nhập **Codex CLI** bằng `codex login` (đọc `~/.codex/auth.json`), hoặc dán token Codex trong **Settings**

## Yêu cầu

- macOS 14+
- Build từ source: Xcode 15+

## Build ZIP / DMG trên máy

```bash
chmod +x scripts/build-release.sh
./scripts/build-release.sh
```

Kết quả trong `dist/`:

- `Usagress.app`
- `Usagress-<version>.zip`
- `Usagress-<version>.dmg`

Luôn phát hành bản **universal** (`arm64` + `x86_64`). Script release sẽ kiểm tra điều này.

Gán version tùy chọn:

```bash
VERSION=1.0.0 ./scripts/build-release.sh
```

## Đăng lên GitHub

1. Commit và push code
2. Chạy `./scripts/build-release.sh` và đính kèm DMG/ZIP **universal** từ `dist/`  
   (hoặc dùng tag + Actions **sau khi** chắc CI cũng ra bản universal)
3. Trên trang Release, đính binary và dán hướng dẫn **Mở lần đầu** ở trên
4. **Không** để lẫn DMG chỉ `arm64` trên cùng một Release — user dễ tải nhầm

Tạo tag (tuỳ chọn, cho Actions):

```bash
git tag v1.0.0
git push origin v1.0.0
```

## Build & chạy bằng Xcode

```bash
open Usagress/Usagress.xcodeproj
```

Chọn scheme **Usagress**, rồi Run (`⌘R`).

## Credentials

### Claude

Thứ tự tìm credential:

1. Token đã lưu trong Keychain Usagress (khi bật “Prefer saved Claude token”)
2. `~/.claude/.credentials.json`
3. Keychain `Claude Code-credentials`
4. Token đã lưu (fallback)

### Codex

Thứ tự tìm credential:

1. Token đã lưu trong Keychain Usagress (khi bật “Prefer saved Codex token”)
2. `~/.codex/auth.json` từ `codex login`
3. Token đã lưu (fallback)

Nếu tự nhận thất bại: mở menu Usagress → **Settings** → dán token.

## Giao diện

- Menu bar (đóng): nhãn `Claude` / `Codex` + thanh tiến trình + `%` (mặc định ưu tiên session Claude, không có thì Codex)
- Dropdown: từng khối Claude / Codex với Session / Weekly, badge trạng thái, refresh, settings, quit
- Settings → **Menu bar display**: chọn Automatic / Claude Session|Weekly / Codex Session|Weekly

## Giới hạn khi phát hành kiểu này

- Không phải bản App Store
- Chưa ký Developer ID / notarize — **mọi bản tải từ internet đều cần bước Gatekeeper lần đầu**
- API usage Claude / Codex có thể đổi; Codex dùng API usage nội bộ của ChatGPT
