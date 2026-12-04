#!/usr/bin/env bash
# backup-with-rotation.sh - compressed tar backups with retention.
# Usage: ./backup-with-rotation.sh <source_dir> <backup_dir> [keep=7]
set -euo pipefail
src=${1:?Usage: $0 <source_dir> <backup_dir> [keep]}
dst=${2:?Usage: $0 <source_dir> <backup_dir> [keep]}
keep=${3:-7}
[[ -d $src ]] || { echo "Source not found: $src"; exit 1; }
mkdir -p "$dst"

name="$(basename "$src")-$(date +%Y%m%d-%H%M%S).tar.gz"
tar -czf "$dst/$name" -C "$(dirname "$src")" "$(basename "$src")"
sha256sum "$dst/$name" > "$dst/$name.sha256"
echo "Created $dst/$name ($(du -h "$dst/$name" | cut -f1))"

# retention: keep newest $keep archives
ls -1t "$dst"/"$(basename "$src")"-*.tar.gz 2>/dev/null | tail -n +$((keep + 1)) | while read -r old; do
    rm -f -- "$old" "$old.sha256"; echo "Removed old backup: $old"
done
