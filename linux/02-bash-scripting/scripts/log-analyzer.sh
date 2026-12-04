#!/usr/bin/env bash
# log-analyzer.sh - summarize an nginx/apache access log.
# Usage: ./log-analyzer.sh /var/log/nginx/access.log
set -euo pipefail
log=${1:?Usage: $0 <access.log>}
[[ -r $log ]] || { echo "Cannot read $log"; exit 1; }

echo "== Top 10 client IPs =="
awk '{print $1}' "$log" | sort | uniq -c | sort -nr | head -10
echo; echo "== Status code counts =="
awk '{print $9}' "$log" | sort | uniq -c | sort -nr
echo; echo "== Top 10 requested URLs =="
awk '{print $7}' "$log" | sort | uniq -c | sort -nr | head -10
echo; echo "== 5xx errors =="
awk '$9 ~ /^5/' "$log" | tail -10
