#!/usr/bin/env bash
# docker-cleanup.sh - show usage, then prune unused Docker objects (asks first).
# Usage: ./docker-cleanup.sh [--yes]
set -euo pipefail
command -v docker &>/dev/null || { echo "docker not installed"; exit 1; }
echo "== Before =="; docker system df
if [[ ${1:-} != "--yes" ]]; then
    read -r -p "Remove stopped containers, unused networks, dangling images? [y/N] " a
    [[ $a =~ ^[Yy]$ ]] || { echo "Aborted."; exit 0; }
fi
docker system prune -f
docker builder prune -f
echo "== After =="; docker system df
