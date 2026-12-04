#!/usr/bin/env bash
# setup-ssh-key.sh - create an ed25519 key (if missing) and install it on a server.
# Usage: ./setup-ssh-key.sh user@host
set -euo pipefail
target=${1:?Usage: $0 user@host}
key=$HOME/.ssh/id_ed25519
mkdir -p "$HOME/.ssh"; chmod 700 "$HOME/.ssh"
[[ -f $key ]] || ssh-keygen -t ed25519 -f "$key" -C "$(whoami)@$(hostname)"
ssh-copy-id -i "$key.pub" "$target"
echo "Test with: ssh -i $key $target"
