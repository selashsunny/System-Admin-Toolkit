# 🔑 SSH & Remote Administration

## Level: Beginner → Pro

### Connect
```bash
ssh user@host
ssh -p 2222 user@host
ssh -i ~/.ssh/id_ed25519 user@host
ssh user@host 'uptime; df -h'          # run a command
```

### Key-based login
```bash
ssh-keygen -t ed25519 -C "me@laptop"
ssh-copy-id user@host                   # installs public key
ssh-add ~/.ssh/id_ed25519               # use ssh-agent
```
Permissions matter: `~/.ssh` = 700, `authorized_keys` = 600, private key = 600.

### Client config (`~/.ssh/config`)
See [`scripts/ssh_config.example`](scripts/ssh_config.example).
```bash
ssh web1        # instead of ssh -i key -p 2222 deploy@10.0.0.10
```

### Hardening the server (`/etc/ssh/sshd_config`)
See [`scripts/sshd_config.hardened`](scripts/sshd_config.hardened).
```bash
sudo sshd -t && sudo systemctl reload ssh     # ALWAYS test, keep a 2nd session open
```

### Tunnels
```bash
ssh -L 8080:localhost:80 user@host         # local forward: my:8080 -> host's :80
ssh -R 9000:localhost:3000 user@host       # remote forward
ssh -D 1080 user@host                      # SOCKS proxy
ssh -J jump@bastion user@internal          # jump host / bastion
```

### File transfer
```bash
scp file user@host:/tmp/
scp -r dir user@host:/srv/
rsync -avzP -e ssh dir/ user@host:/srv/dir/
sftp user@host
sshfs user@host:/data /mnt/remote
```

### Run on many servers
```bash
for h in web1 web2 db1; do echo "== $h =="; ssh "$h" uptime; done
# better: ansible, pssh, or parallel-ssh
```

### Persistent sessions
`tmux new -s work` → detach `Ctrl+b d` → `tmux attach -t work`

### Other remote tools
Mosh (flaky networks), Cockpit (web UI on :9090), VNC/xrdp (GUI), WireGuard/OpenVPN (VPN).

### Troubleshooting
```bash
ssh -vvv user@host                          # client debug
sudo journalctl -u ssh -u sshd -f           # server logs
sudo ss -tlnp | grep :22
```
| Symptom | Likely cause |
|---------|--------------|
| `Permission denied (publickey)` | Wrong key, perms, or user |
| `Connection refused` | sshd down or firewall/port |
| `Connection timed out` | Network/firewall drop |
| `Host key verification failed` | Server rebuilt: `ssh-keygen -R host` |

### Scripts
- [`scripts/setup-ssh-key.sh`](scripts/setup-ssh-key.sh) - generate and deploy a key
- [`scripts/run-on-hosts.sh`](scripts/run-on-hosts.sh) - run a command on a list of hosts
