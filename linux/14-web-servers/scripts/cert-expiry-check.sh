#!/usr/bin/env bash
# cert-expiry-check.sh - days until TLS certificate expiry for one or more hosts.
# Usage: ./cert-expiry-check.sh example.com github.com:443
set -uo pipefail
warn_days=${WARN_DAYS:-21}
[[ $# -ge 1 ]] || { echo "Usage: $0 host[:port] ..."; exit 1; }
for t in "$@"; do
    host=${t%%:*}; port=443; [[ $t == *:* ]] && port=${t##*:}
    end=$(echo | timeout 10 openssl s_client -connect "$host:$port" -servername "$host" 2>/dev/null | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2)
    if [[ -z $end ]]; then echo "ERROR  $host:$port could not read certificate"; continue; fi
    days=$(( ( $(date -d "$end" +%s) - $(date +%s) ) / 86400 ))
    (( days < warn_days )) && status="WARN " || status="OK   "
    printf '%s %-30s expires in %4d days (%s)\n' "$status" "$host:$port" "$days" "$end"
done
