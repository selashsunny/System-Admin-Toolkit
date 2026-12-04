# Lab 13 - Ansible Fleet Management 🔴
**Time:** 75 min · **Needs:** control node + 2 target VMs (SSH key access)

## Steps
1. Install: `sudo apt install ansible`; edit [`inventory.ini`](../linux/12-automation/scripts/inventory.ini) with your IPs.
2. Ad-hoc: `ansible all -i inventory.ini -m ping`, `-m command -a "uptime"`, `-m apt -a "name=htop state=present" --become`.
3. Run [`playbook-webserver.yml`](../linux/12-automation/scripts/playbook-webserver.yml) with `--check --diff`, then for real.
4. **Idempotency test:** run again - everything should be `ok` (no `changed`).
5. Write your own playbook: create user `deploy`, install your SSH key, set sudoers drop-in, configure UFW.
6. Use a variable file, a handler (restart service on config change), and a Jinja2 template for `nginx.conf`.
7. Organise as a **role**: `ansible-galaxy init webserver`.

## Verify
Both servers converge to identical state; second run changes nothing.

## Challenge
Add a Windows host via WinRM and run `win_ping` and `win_feature`.
