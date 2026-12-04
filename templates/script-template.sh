#!/usr/bin/env bash
#
# Name:        script-template.sh
# Description: Starting point for new Bash scripts.
# Usage:       ./script-template.sh [-v] [-h] <argument>
# Requires:    bash 4+
#
set -euo pipefail
IFS=$'\n\t'

readonly SCRIPT_NAME="$(basename "$0")"
VERBOSE=0

usage() {
    cat <<USAGE
Usage: $SCRIPT_NAME [-v] [-h] <argument>
  -v   verbose output
  -h   show this help
USAGE
}

log()  { printf '[%s] %s\n' "$(date +'%F %T')" "$*"; }
vlog() { (( VERBOSE )) && log "$*" || true; }
die()  { log "ERROR: $*" >&2; exit 1; }

cleanup() { vlog "cleanup done"; }
trap cleanup EXIT

main() {
    while getopts ":vh" opt; do
        case $opt in
            v) VERBOSE=1 ;;
            h) usage; exit 0 ;;
            *) usage; exit 1 ;;
        esac
    done
    shift $((OPTIND - 1))

    [[ $# -ge 1 ]] || { usage; exit 1; }
    vlog "argument = $1"
    log "Hello from $SCRIPT_NAME with: $1"
}

main "$@"
