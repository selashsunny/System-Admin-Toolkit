#!/usr/bin/env bash
# disk-report.sh - disk space, inode usage and biggest directories.
# Usage: sudo ./disk-report.sh [path]   (default: /)
set -uo pipefail
path=${1:-/}
echo "== Space =="; df -hT -x tmpfs -x devtmpfs
echo; echo "== Inodes =="; df -i -x tmpfs -x devtmpfs
echo; echo "== Largest directories under $path (1 level) =="
du -xh --max-depth=1 "$path" 2>/dev/null | sort -rh | head -15
