---
name: mac-disk-cleanup
description: Audit macOS disk usage, find reclaimable caches and developer build artifacts, and clean user-approved items safely. Use when the user asks to check Mac SSD/storage capacity, find what is taking up disk space, clean macOS caches, free up storage, or run a developer disk cleanup.
---

# macOS Disk Cleanup

Audit macOS SSD usage and safely reclaim disk space without risking user data, tool binaries, or IDE chat histories.

## Core Rules

1. **Read-only first**: Never delete anything until the user explicitly confirms which items to clean.
2. **Never cross filesystem boundaries**: Always pass `-x` to `du` (e.g., `du -shx`) so virtual mounts like `~/Library/Developer/CoreDevice/DeviceFS` are never miscounted as local SSD usage or traversed by `rm`.
3. **Preserve binaries, configs, and credentials**: Never delete entire tool directories (`~/.bun`, `~/.cargo`, `~/.codex`, `~/.grok`, `~/.claude`, etc.). Only remove their cache/session subdirectories while keeping `bin/`, config files, and auth tokens intact.
4. **Protect local-only databases**: Warn explicitly before touching databases without automatic cloud sync (e.g., Cursor's `globalStorage/state.vscdb` stores local chat history).
5. **Verify before and after**: Record APFS free space before cleanup and report exact space reclaimed afterward.

## Workflow

### Step 1: Run Read-Only Scan

Execute the bundled read-only scan script first:

```bash
bash scripts/scan_disk.sh
```

If major directories (`~/Desktop`, `~/Library/Application Support`, `~/Library/Containers`, `~/Library/Developer`, `~/Library/Caches`) show large usage, drill one level deeper with `du -shx` in parallel to pinpoint exact space hogs.

### Step 2: Classify Findings into Three Tiers

Present findings concisely using three risk tiers with exact paths and sizes:

- **Tier 1 — Low Risk (Safe to Delete)**: Rebuildable caches and build artifacts (Xcode `DerivedData`, `iOS DeviceSupport`, `CoreSimulator` devices/caches, `~/Library/Caches/*` non-system caches, `go-build`, `~/.bun/install/cache`, `~/.npm/_cacache`, `~/.cargo/registry`, `~/.cache/*`, Chrome `Service Worker/CacheStorage`, `OptGuideOnDeviceModel`, `GoogleUpdater`, IDE `CachedData`/`logs`/`snapshots`, project `.derived`/`.next`/`dist`).
- **Tier 2 — Medium Risk (Confirm Before Deleting)**: Temporary clones/PR review repos, merged `git worktree` directories, unused `xcrun simctl` runtimes, local VM images, AI CLI session/worktree archives, `~/Downloads` media, unused SDKs (`~/Library/Android`, `~/.rustup`), and local-only IDE databases (explicitly note cloud-sync status).
- **Tier 3 — Personal & App-Managed Data (Do Not `rm` Directly)**: Chat app containers (WeChat, Lark/Feishu, Telegram, QQ, Slack), media caches (music/podcasts), large `/Applications`, and personal archives. Recommend cleaning via each app's built-in storage settings or archiving to external storage.

Ask the user which specific items or tiers they want cleaned.

### Step 3: Execute Approved Cleanup Safely

After user confirmation:
- Delete **only** the approved targets.
- For read-only cached files (e.g., `~/Library/Caches/dotslash`), run `chmod -R u+w` before removing.
- For Xcode simulator runtimes, use `xcrun simctl runtime delete <UUID>` rather than manual deletion.
- Never manually delete `/private/var/folders` or `/private/var/vm`; advise restarting macOS instead.
- Never run `rm` inside `~/Library/Developer/CoreDevice/DeviceFS`.

### Step 4: Verify Reclaimed Space

Run a final check and report before/after numbers:

```bash
df -h / /System/Volumes/Data
diskutil apfs list | grep -E "APFS Container Reference|Size \(Capacity|Capacity In Use|Capacity Not Allocated"
```

Summarize:
- Before vs. after used/free space and net GB reclaimed
- Exact items cleaned (noting any preserved binaries/configs)
- Any skipped or read-only/mounted paths explained factually

## Additional Resources

- For a comprehensive macOS developer cleanup catalog, safety redlines, and common pitfalls, read [reference.md](reference.md).
- Read-only scanner script: `scripts/scan_disk.sh` (execute, do not modify user files).
