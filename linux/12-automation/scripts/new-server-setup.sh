#!/usr/bin/env bash
# new-server-setup.sh - baseline for a fresh Ubuntu/Debian server.
# Usage: sudo ./new-server-setup.sh <admin-username> "<ssh-public-key>"
# It: updates, installs tools, creates an admin user with key login, enables firewall + fail2ban.
# WARNING: disables SSH password login. Make sure your key works first (script verifies key was provided).
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Run as root."; exit 1; }
user=${1:?Usage: $0 <admin-username> "<ssh-public-key>"}
pubkey=${2:?Provide an SSH public key string}

export DEBIAN_FRONTEND=noninteractive
apt-get update && apt-get -y upgrade
apt-get -y install ufw fail2ban unattended-upgrades curl git vim htop tmux

id "$user" &>/dev/null || adduser --disabled-password --gecos "" "$user"
usermod -aG sudo "$user"
install -d -m 700 -o "$user" -g "$user" "/home/$user/.ssh"
echo "$pubkey" > "/home/$user/.ssh/authorized_keys"
chown "$user:$user" "/home/$user/.ssh/authorized_keys"; chmod 600 "/home/$user/.ssh/authorized_keys"

# Allow passwordless sudo only if you want it; default keeps password prompt (account has no password -> set one!)
echo "Set a password for $user:  passwd $user"

cat > /etc/ssh/sshd_config.d/99-hardening.conf <<'CFG'
PermitRootLogin no
PasswordAuthentication no
MaxAuthTries 3
X11Forwarding no
CFG
sshd -t && systemctl reload ssh

ufw default deny incoming; ufw default allow outgoing; ufw allow OpenSSH; ufw --force enable
systemctl enable --now fail2ban unattended-upgrades
echo "Done. Test login as $user in a NEW terminal before closing this session."
