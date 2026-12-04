#!/usr/bin/env bash
# ping-sweep.sh - list responding hosts in a /24 you own.
# Usage: ./ping-sweep.sh 192.168.1
set -uo pipefail
net=${1:?Usage: $0 <first-three-octets e.g. 192.168.1>}
for i in {1..254}; do
    ( ping -c1 -W1 "$net.$i" &>/dev/null && echo "$net.$i is up" ) &
done
wait
