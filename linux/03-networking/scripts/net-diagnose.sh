#!/usr/bin/env bash
# net-diagnose.sh - walk up the stack: link -> IP -> gateway -> internet -> DNS -> HTTPS.
# Usage: ./net-diagnose.sh [hostname]   (default: example.com)
set -uo pipefail
host=${1:-example.com}
pass() { echo "[ OK ] $*"; }
fail() { echo "[FAIL] $*"; }

echo "1) Interfaces"; ip -br a
gw=$(ip route | awk '/^default/ {print $3; exit}')
if [[ -z ${gw:-} ]]; then fail "No default gateway"; else
    pass "Default gateway $gw"
    ping -c2 -W2 "$gw" &>/dev/null && pass "Gateway reachable" || fail "Gateway unreachable (L2/L3 issue)"
fi
ping -c2 -W2 1.1.1.1 &>/dev/null && pass "Internet by IP (1.1.1.1)" || fail "No internet by IP (ISP/route/firewall)"
if getent hosts "$host" &>/dev/null; then pass "DNS resolves $host -> $(getent hosts "$host" | awk '{print $1; exit}')"
else fail "DNS cannot resolve $host (check /etc/resolv.conf, resolvectl)"; fi
if command -v curl &>/dev/null; then
    code=$(curl -s -o /dev/null -m 8 -w '%{http_code}' "https://$host" || true)
    [[ $code =~ ^[23] ]] && pass "HTTPS $host -> $code" || fail "HTTPS $host -> ${code:-no response}"
fi
