# Lab 05 - SSH Keys & Hardening 🟡
**Time:** 45 min · **Needs:** Two machines/VMs (client + server)

## Steps
1. **Client:** `ssh-keygen -t ed25519 -C lab05` → `ssh-copy-id user@server` → `ssh user@server`.
2. **Server:** back up config: `sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak`.
3. Apply settings from [`sshd_config.hardened`](../linux/09-ssh-remote-admin/scripts/sshd_config.hardened) (use `/etc/ssh/sshd_config.d/99-lab.conf`).
4. `sudo sshd -t && sudo systemctl reload ssh` - **keep your first session open!**
5. From a **new** terminal: key login works; `ssh -o PubkeyAuthentication=no user@server` is rejected.
6. Create `~/.ssh/config` with a `Host lab` alias; connect with `ssh lab`.
7. Tunnel: on server run `python3 -m http.server 8000 --bind 127.0.0.1`; on client `ssh -L 9000:127.0.0.1:8000 lab` and `curl localhost:9000`.
8. Install fail2ban and watch bans: `sudo fail2ban-client status sshd`.

## Verify
Password login is refused, key login works, tunnel serves the page.

## Cleanup
Remove the drop-in file, `sudo systemctl reload ssh`.

## Challenge
Set up a bastion host: `ProxyJump` to a third VM that has no public access.
