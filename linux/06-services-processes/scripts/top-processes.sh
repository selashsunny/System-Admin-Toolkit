#!/usr/bin/env bash
# top-processes.sh - show top N CPU and memory consumers.
# Usage: ./top-processes.sh [N]
n=${1:-10}
echo "== Top $n by CPU =="; ps -eo pid,ppid,user,%cpu,%mem,etime,comm --sort=-%cpu | head -n $((n+1))
echo; echo "== Top $n by MEM =="; ps -eo pid,ppid,user,%cpu,%mem,etime,comm --sort=-%mem | head -n $((n+1))
echo; echo "== Zombie processes =="; ps -eo pid,ppid,stat,comm | awk '$3 ~ /^Z/'
