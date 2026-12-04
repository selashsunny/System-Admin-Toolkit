#!/usr/bin/env bash
# backup-rsync.sh - daily snapshot backups using rsync + hard links (space efficient).
# Usage: ./backup-rsync.sh /source/dir /backup/dir [keep_days]
# Each run creates /backup/dir/YYYY-MM-DD; unchanged files are hard-linked to the previous one.
set -euo pipefail
src=${1:?Usage: $0 <source> <dest> [keep_days]}
dst=${2:?Usage: $0 <source> <dest> [keep_days]}
keep=${3:-14}
today=$(date +%F)
mkdir -p "$dst"
latest=$(find "$dst" -mindepth 1 -maxdepth 1 -type d -name '20*' ! -name "$today" | sort | tail -1 || true)

rsync -aH --delete ${latest:+--link-dest="$latest"} "${src%/}/" "$dst/$today/"
echo "Backup complete: $dst/$today"
find "$dst" -mindepth 1 -maxdepth 1 -type d -name '20*' -mtime +"$keep" -exec rm -rf {} +
