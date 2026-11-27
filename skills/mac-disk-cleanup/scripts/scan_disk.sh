#!/usr/bin/env bash
# Read-only macOS disk usage scanner.
# Uses `du -shx` everywhere to stay on the local filesystem and avoid virtual mounts (e.g. CoreDevice/DeviceFS).

set -u

section() {
  printf "\n=== %s ===\n" "$1"
}

section "APFS & Disk Capacity"
df -h / /System/Volumes/Data 2>/dev/null
diskutil apfs list 2>/dev/null | grep -E "APFS Container Reference|Size \(Capacity|Capacity In Use|Capacity Not Allocated" | head -n 12

section "Local Time Machine Snapshots"
tmutil listlocalsnapshots / 2>/dev/null || true

section "System & Applications"
du -shx /Applications /opt/homebrew /usr/local /Library/Developer /Library/Caches /private/var/folders /private/var/vm 2>/dev/null | sort -hr

section "Home Visible Directories (excluding Library)"
find "$HOME" -maxdepth 1 -mindepth 1 ! -name '.*' ! -name 'Library' -exec du -shx {} + 2>/dev/null | sort -hr | head -n 15

section "Home Hidden Directories (Top 15)"
find "$HOME" -maxdepth 1 -mindepth 1 -name '.*' ! -name '.Trash' -exec du -shx {} + 2>/dev/null | sort -hr | head -n 15

section "Trash"
du -shx "$HOME/.Trash" 2>/dev/null || true

section "~/Library Top Directories"
du -shx \
  "$HOME/Library/Application Support" \
  "$HOME/Library/Developer" \
  "$HOME/Library/Containers" \
  "$HOME/Library/Caches" \
  "$HOME/Library/Group Containers" \
  "$HOME/Library/Android" \
  "$HOME/Library/Mail" \
  "$HOME/Library/Messages" \
  "$HOME/Library/Logs" 2>/dev/null | sort -hr

section "Xcode & Simulators"
du -shx \
  "$HOME/Library/Developer/CoreSimulator" \
  "$HOME/Library/Developer/Xcode/DerivedData" \
  "$HOME/Library/Developer/Xcode/iOS DeviceSupport" \
  "$HOME/Library/Developer/Xcode/Archives" 2>/dev/null | sort -hr
if command -v xcrun >/dev/null 2>&1; then
  xcrun simctl runtime list 2>/dev/null | grep -E "iOS|watchOS|tvOS|visionOS|Total Disk Images" || true
fi

section "~/Library/Caches (Top 12)"
du -shx "$HOME/Library/Caches"/* 2>/dev/null | sort -hr | head -n 12

section "~/Library/Application Support (Top 12)"
du -shx "$HOME/Library/Application Support"/* 2>/dev/null | sort -hr | head -n 12

section "~/Library/Containers (Top 10)"
du -shx "$HOME/Library/Containers"/* 2>/dev/null | sort -hr | head -n 10

section "~/Library/Group Containers (Top 8)"
du -shx "$HOME/Library/Group Containers"/* 2>/dev/null | sort -hr | head -n 8
