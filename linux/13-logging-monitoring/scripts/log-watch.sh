#!/usr/bin/env bash
# log-watch.sh - follow a log and print a line (or run a handler) when a pattern matches.
# Usage: sudo ./log-watch.sh /var/log/auth.log 'Failed password' [handler-command]
set -uo pipefail
file=${1:?Usage: $0 <logfile> <regex> [handler]}; pattern=${2:?}; handler=${3:-}
[[ -r $file ]] || { echo "Cannot read $file"; exit 1; }
tail -Fn0 "$file" | while read -r line; do
    if [[ $line =~ $pattern ]]; then
        echo "$(date '+%F %T') MATCH: $line"
        [[ -n $handler ]] && "$handler" "$line"
    fi
done
