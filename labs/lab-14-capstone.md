# Lab 14 - Capstone: Secure, Monitored Web Server 🏁
**Time:** 3-4 hours · Combine everything you learned.

## Requirements
1. **Provision** a fresh Ubuntu server (VM/cloud). Use [`new-server-setup.sh`](../linux/12-automation/scripts/new-server-setup.sh).
2. **Web:** install Nginx, serve a static site, add HTTPS (Let's Encrypt or self-signed), redirect HTTP→HTTPS ([`nginx-site.conf`](../linux/14-web-servers/scripts/nginx-site.conf)).
3. **App:** run a small app (Flask/Node) in Docker; reverse-proxy `/api` to it.
4. **Security:** SSH keys only, UFW (22/80/443), fail2ban, unattended-upgrades, sysctl hardening, Lynis score ≥ 80.
5. **Storage:** put `/var/www` and Docker data on a separate LVM volume.
6. **Backups:** nightly systemd timer → tar + rsync to another host; document restore and **test it**.
7. **Monitoring:** `health-check.sh` via cron/timer + alerts; cert expiry check ([`cert-expiry-check.sh`](../linux/14-web-servers/scripts/cert-expiry-check.sh)); logrotate for app logs.
8. **Automation:** everything reproducible with an Ansible playbook in Git.
9. **Documentation:** a `README` with architecture diagram, runbook (start/stop/restore), and a troubleshooting section.

## Grading checklist
- [ ] Rebuild from scratch in < 30 minutes using your playbook
- [ ] Kill nginx / fill disk / drop network → alerts fire and you recover using your runbook
- [ ] No secrets in Git
- [ ] You can justify each security setting

## Stretch goals
Add Prometheus + Grafana, a second web node with a load balancer, Terraform for the VMs, CI pipeline running `shellcheck` and `ansible-lint`.
