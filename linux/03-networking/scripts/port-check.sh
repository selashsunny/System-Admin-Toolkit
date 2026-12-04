#!/usr/bin/env bash
# port-check.sh - test TCP reachability of host:port pairs.
# Usage: ./port-check.sh example.com:443 10.0.0.5:22
set -uo pipefail
[[ $# -ge 1 ]] || { echo "Usage: $0 host:port [host:port ...]"; exit 1; }
for target in "$@"; do
    h=${target%:*}; p=${target##*:}
    if timeout 3 bash -c "</dev/tcp/$h/$p" 2>/dev/null; then echo "OPEN    $h:$p"
    else echo "CLOSED  $h:$p"; fi
done
