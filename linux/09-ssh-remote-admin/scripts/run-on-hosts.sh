#!/usr/bin/env bash
# run-on-hosts.sh - run one command on every host listed in a file (one per line).
# Usage: ./run-on-hosts.sh hosts.txt 'uptime'
set -uo pipefail
hosts=${1:?Usage: $0 hosts.txt 'command'}; cmd=${2:?Usage: $0 hosts.txt 'command'}
while read -r h; do
    [[ -z $h || $h == \#* ]] && continue
    echo "===== $h ====="
    ssh -o BatchMode=yes -o ConnectTimeout=5 "$h" "$cmd" || echo "!! failed on $h"
done < "$hosts"
