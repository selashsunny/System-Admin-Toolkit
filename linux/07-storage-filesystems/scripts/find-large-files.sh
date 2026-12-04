#!/usr/bin/env bash
# find-large-files.sh - list the N biggest files under a path.
# Usage: ./find-large-files.sh /var 20
set -euo pipefail
path=${1:-/}; n=${2:-20}
find "$path" -xdev -type f -printf '%s %p\n' 2>/dev/null | sort -nr | head -n "$n" \
  | awk '{ s=$1; $1=""; printf "%8.1f MB %s\n", s/1048576, $0 }'
