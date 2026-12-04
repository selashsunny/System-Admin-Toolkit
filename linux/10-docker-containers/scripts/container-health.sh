#!/usr/bin/env bash
# container-health.sh - report containers that are unhealthy, restarting or exited abnormally.
set -uo pipefail
echo "== Unhealthy =="; docker ps --filter health=unhealthy --format '{{.Names}}\t{{.Status}}'
echo; echo "== Restarting =="; docker ps --filter status=restarting --format '{{.Names}}\t{{.Status}}'
echo; echo "== Exited with non-zero code =="; docker ps -a --filter status=exited --format '{{.Names}}\t{{.Status}}' | grep -v '(0)' || true
echo; echo "== Resource usage =="; docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}'
