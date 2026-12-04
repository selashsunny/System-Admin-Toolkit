#!/usr/bin/env bash
# list-installed-since.sh - show packages installed in the last N days (default 7).
# Usage: ./list-installed-since.sh [days]
set -euo pipefail
days=${1:-7}
if command -v dpkg &>/dev/null && [[ -f /var/log/dpkg.log ]]; then
    find /var/log -name 'dpkg.log*' -mtime -"$days" -print0 | xargs -0 zgrep -h " install " 2>/dev/null | sort | awk '{print $1,$2,$4,$5}'
elif command -v rpm &>/dev/null; then
    rpm -qa --last | awk -v d="$(date -d "-$days days" +%s)" '{cmd="date -d \""$2" "$3" "$4" "$5" "$6" "$7"\" +%s"; cmd | getline t; close(cmd); if (t>=d) print}'
else echo "Unsupported system"; exit 1; fi
