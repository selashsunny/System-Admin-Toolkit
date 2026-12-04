#!/usr/bin/env bash
# bulk-rename.sh - replace a string in file names. Dry-run by default.
# Usage: ./bulk-rename.sh <dir> <old> <new> [--apply]
set -euo pipefail
[[ $# -ge 3 ]] || { echo "Usage: $0 <dir> <old> <new> [--apply]"; exit 1; }
dir=$1; old=$2; new=$3; apply=${4:-}

while IFS= read -r -d '' f; do
    base=$(basename "$f")
    [[ $base == *"$old"* ]] || continue
    target="$(dirname "$f")/${base//"$old"/"$new"}"
    if [[ $apply == "--apply" ]]; then mv -n -- "$f" "$target"; echo "renamed: $f -> $target"
    else echo "[dry-run] $f -> $target"; fi
done < <(find "$dir" -maxdepth 1 -type f -print0)
