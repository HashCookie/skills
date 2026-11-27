# macOS Developer Disk Cleanup Reference

Detailed directory map, safety guardrails, and known macOS pitfalls for disk audits.

## 1. Known Pitfalls & Redlines

| Path | Why It Is Tricky | Safe Handling |
|---|---|---|
| `~/Library/Developer/CoreDevice/DeviceFS` | Virtual mount point for paired iOS devices (`df -h` shows 0 B local usage). `du` without `-x` reports tens of GB and `rm -rf` hangs with `Operation not permitted`. | Always use `du -shx`. Never `rm` inside `DeviceFS`. |
| `~/.bun` | Contains both `bin/` (the `bun` binary itself) and `install/cache/` (often multiple GB). | Only delete `~/.bun/install/cache`. Keep `~/.bun/bin`. |
| `~/.cargo` | Contains `bin/` (Rust tools) and `env` alongside `registry/`. | Only delete `~/.cargo/registry` and `~/.cargo/git`. Keep `~/.cargo/bin` and `env`. |
| `~/Library/Application Support/Cursor/User/globalStorage/state.vscdb` | SQLite database storing local Chat/Composer/Agent history. **Not automatically cloud-synced** across machines. | Warn the user before deleting. Only delete after quitting Cursor if the user confirms old chats are not needed. |
| `~/.codex`, `~/.grok`, `~/.claude`, `~/.gemini` | Mix small config/auth files with multi-GB `sessions/`, `worktrees/`, `downloads/`, `cache/`, and SQLite logs. | Inspect subdirectories first; delete large session/cache/worktree folders while keeping config/auth files. |
| `/private/var/folders`, `/private/var/vm` | Active macOS runtime caches and swap/sleep images. | Never `rm` manually; advise restarting macOS. |
| `~/Library/Caches/dotslash` | Contains read-only app bundles that fail plain `rm -rf`. | Run `chmod -R u+w ~/Library/Caches/dotslash` first, then `rm -rf`. |

## 2. Common High-Yield Cleanup Targets

### Xcode & Mobile Development
- `~/Library/Developer/Xcode/DerivedData/*` — Build artifacts (always safe).
- `~/Library/Developer/Xcode/iOS DeviceSupport/*` — Old iOS debug symbols (safe; Xcode re-fetches for connected devices).
- `~/Library/Developer/CoreSimulator/Devices/*` & `Caches/*` — Simulator data; prefer `xcrun simctl delete unavailable` or `xcrun simctl erase all`.
- Simulator Runtimes (`xcrun simctl runtime list`) — Often 7–10 GB per iOS runtime; remove unused ones with `xcrun simctl runtime delete <UUID>`.
- `~/Library/Caches/CocoaPods` & `~/Library/Caches/org.swift.swiftpm` — Dependency caches.
- `~/Library/Android` — Android SDK & emulator images (only if no longer developing for Android).

### Package Managers & Build Caches
- `~/Library/Caches/go-build` — Go build cache (`go clean -cache`).
- `~/.bun/install/cache` — Bun install cache.
- `~/.npm/_cacache`, `~/.npm/_npx` — npm cache (`npm cache clean --force`).
- `~/Library/pnpm/store` or `~/.pnpm-store` — pnpm store (`pnpm store prune`).
- `~/.cargo/registry`, `~/.cargo/git` — Cargo crate cache.
- `~/Library/Caches/Homebrew` — Homebrew download cache (`brew cleanup -s`).
- `~/.cache/*` — Generic XDG caches (pip, uv, huggingface, playwright, etc.; inspect before clearing if large ML models are cached).
- Project-local build artifacts: `.derived`, `.next`, `dist`, `build`, `target`, unused `git worktree` directories, temporary PR review clones.

### Browsers
- **Chrome**:
  - `~/Library/Application Support/Google/Chrome/OptGuideOnDeviceModel` — On-device Gemini Nano model (often ~4 GB, safe to delete).
  - `~/Library/Application Support/Google/Chrome/Default/Service Worker/CacheStorage/*` & `ScriptCache/*` — Offline web caches (keep registration DBs to preserve logins/PWAs).
  - `~/Library/Application Support/Google/GoogleUpdater` — Old Chrome updater packages.
- **Safari**: Clear via Safari Settings → Privacy / Advanced (avoid deleting container root directly).

### Electron & Productivity Apps
- **Cursor**: `snapshots/`, `CachedData/`, `logs/` are safe to clear; `User/globalStorage/state.vscdb` holds local chat history (confirm first).
- **Notion**: `~/Library/Application Support/Notion/Partitions` — Offline web/media cache (data is cloud-hosted; quit Notion before clearing).
- **App Updaters**: Look for `*/updates` folders inside `~/Library/Application Support/*`.

### App-Managed Data (Clean Inside the App)
Never blindly `rm -rf` these containers; guide the user to each app's built-in storage manager:
- **WeChat**: `~/Library/Containers/com.tencent.xinWeChat` → Settings → General → Storage.
- **Lark / Feishu**: `~/Library/Application Support/LarkShell` → Settings → General → Clear Cache.
- **Telegram**: `~/Library/Group Containers/*.ru.keepcoder.Telegram` → Settings → Data and Storage → Storage Usage.
- **Music / Podcasts**: Clear offline cache in app settings.
- **Local Time Machine Snapshots**: Check with `tmutil listlocalsnapshots /`; thin if needed via `tmutil deletelocalsnapshots <date>`.
