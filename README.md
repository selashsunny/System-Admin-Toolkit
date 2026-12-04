# 🛠️ SysAdmin Toolkit

> A practical collection of **Linux and Windows** scripts, commands, notes, troubleshooting guides and hands-on labs for **system administration, networking, security and automation**, from first-day beginner to seasoned pro.

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Shell](https://img.shields.io/badge/shell-bash-green.svg)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B%20%7C%207-blue.svg)
![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)

---

## 📚 Table of Contents

| # | Topic | What you will find |
|---|-------|--------------------|
| 01 | [🐧 Linux Administration](01-linux-administration/) | Boot process, filesystem hierarchy, essential commands, system info script |
| 02 | [💻 Bash & Shell Scripting](02-bash-scripting/) | Syntax, safe-script template, functions, arrays, traps, examples |
| 03 | [🌐 Networking](03-networking/) | IP, DNS, routing, firewall basics, `ss`, `tcpdump`, diagnostic scripts |
| 04 | [🔐 Linux Security](04-linux-security/) | Hardening checklist, firewall, fail2ban, auditing, audit script |
| 05 | [📦 Package Management](05-package-management/) | apt, dnf/yum, zypper, pacman, snap, flatpak, repos |
| 06 | [⚙️ Services & Processes](06-services-processes/) | systemd, journalctl, signals, `top`, `nice`, service watchdog |
| 07 | [💾 Storage & Filesystems](07-storage-filesystems/) | Partitions, ext4/xfs, LVM, RAID, mount, fstab, disk report |
| 08 | [👤 Users & Permissions](08-users-permissions/) | Users, groups, chmod/chown, ACLs, sudo, user audit |
| 09 | [🔑 SSH & Remote Admin](09-ssh-remote-admin/) | Keys, config, tunnels, hardened `sshd_config`, `scp`/`rsync` |
| 10 | [🐳 Docker & Containers](10-docker-containers/) | Images, volumes, networks, Compose, cleanup, best practices |
| 11 | [🔧 Troubleshooting](11-troubleshooting/) | Systematic method, CPU/RAM/disk/network playbooks, diagnostics collector |
| 12 | [🤖 Automation](12-automation/) | cron, systemd timers, backups, Ansible, CI ideas |
| 13 | [🧪 Practical Labs](13-practical-labs/) | 20 hands-on labs: beginner, intermediate, advanced |
| 14 | [🪟 Windows Administration](14-windows/) | PowerShell scripts, CMD, AD, networking, security, event logs |
| 15 | [📈 Monitoring & Logging](15-monitoring-logging/) | rsyslog, journald, logrotate, Prometheus/Grafana, SNMP |
| 16 | [🌍 Web Servers](16-web-servers/) | nginx, Apache, TLS with Let's Encrypt, reverse proxy |
| 17 | [🧰 Extras](17-extras/) | Git, performance tuning, databases, interview questions, cheat sheets |

Also see **[docs/LEARNING-PATH.md](docs/LEARNING-PATH.md)** for a beginner-to-pro roadmap and **[docs/CHEATSHEET.md](docs/CHEATSHEET.md)** for a one-page command reference.

---

## 🚀 Quick Start: one launcher for everything

`toolkit.sh` is a single menu that finds and runs **every script in this repo**, opens all notes and labs, searches the repo and saves system reports. No need to remember paths or commands.

```bash
git clone https://github.com/<your-username>/sysadmin-toolkit.git
cd sysadmin-toolkit
chmod +x toolkit.sh
./toolkit.sh              # Linux / macOS / WSL   (use: sudo ./toolkit.sh for full audits)
```

**Windows:** double-click **`toolkit.cmd`** (needs [Git for Windows](https://git-scm.com/download/win) or WSL), or run `./toolkit.sh` in Git Bash. Right-click → *Run as administrator* for admin-level checks.

```
 1) Run a Linux / Bash script            (23 scripts)
 2) Run a Windows / PowerShell script    (10 scripts)
 3) One-click system report              (saved in reports/)
 4) Read notes & guides
 5) Hands-on labs                        (20 labs, beginner to pro)
 6) Quick reference                      (cheat sheet, one-liners, glossary)
 7) Search the whole repo
 8) History & saved reports
 9) Setup help                           (tools check, Windows tips)
```

What makes it friendly:
- **Auto-discovers scripts**: add a new script to any topic folder and it appears in the menu with its description.
- **Safety labels**: `read-only`, `writes` or `CHANGES`. Anything that changes the system asks for confirmation, and a **Safe preview** (`--dry-run` / `-WhatIf`) is offered whenever the script supports it.
- **Handles privileges**: offers `sudo` on Linux and an Administrator window on Windows when a script needs it.
- **Works across systems**: on Windows, Linux scripts can run inside WSL and PowerShell scripts run natively; on Linux, `.ps1` files run only if `pwsh` is installed.
- **Everything you run is logged** in `~/.sysadmin-toolkit/history.log`.

Command-line mode (no menu), handy for automation:
```bash
./toolkit.sh list                      # every script, mode and description
./toolkit.sh run disk-report -t 80     # run one script by name
./toolkit.sh run Security-Audit        # Windows script (Linux names are lowercase, Windows names are Verb-Noun)
./toolkit.sh report                    # full report into ./reports/
```

You can still run any script directly, for example `./01-linux-administration/scripts/system-info.sh` or `.\14-windows\scripts\System-Info.ps1`.

---

## 🗺️ Repository Layout

```
sysadmin-toolkit/
├── README.md
├── toolkit.sh               # ⭐ interactive launcher (Linux/macOS/WSL/Git Bash)
├── toolkit.cmd              # double-click launcher for Windows
├── docs/                    # Learning path, cheat sheet
├── 01-linux-administration/ # notes + scripts/
├── 02-bash-scripting/       # notes + examples/
├── 03-networking/
├── 04-linux-security/
├── 05-package-management/
├── 06-services-processes/
├── 07-storage-filesystems/
├── 08-users-permissions/
├── 09-ssh-remote-admin/
├── 10-docker-containers/
├── 11-troubleshooting/
├── 12-automation/           # cron, systemd, ansible, scripts
├── 13-practical-labs/
├── 14-windows/              # scripts/ + notes/
├── 15-monitoring-logging/
├── 16-web-servers/
└── 17-extras/
```

Every topic folder has its own `README.md` with concepts, commands and examples. Folders with a `scripts/` directory contain ready-to-run tools.

---

## 🎯 Who Is This For?

| Level | Start here |
|-------|-----------|
| 🌱 **Beginner** | `docs/LEARNING-PATH.md` → 01 → 02 → 08 → 13 (Labs 1-6) |
| 🌿 **Intermediate** | 03 → 06 → 07 → 09 → 11 → 13 (Labs 7-14) |
| 🌳 **Advanced / Pro** | 04 → 10 → 12 → 15 → 16 → 13 (Labs 15-20) |
| 🪟 **Windows admins** | `14-windows/` |

---

## ⚠️ Safety Notes

- Scripts are written to be **read-only by default**. Anything that changes the system supports `--dry-run` or asks for confirmation, and says so in its header.
- **Always read a script before running it**, especially with `sudo`.
- Test in a **VM or lab** first (VirtualBox, VMware, Multipass, WSL2, or a cloud free tier).
- Tested on Ubuntu/Debian and RHEL-family distros. Windows scripts target PowerShell 5.1+ and PowerShell 7.
- Use only on systems you own or are authorised to administer.

---

## 🤝 Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for script style, naming and the pull request checklist.

## 📄 License

[MIT](LICENSE). Free to use, modify and share.

---

⭐ If this helps you, star the repo and share it with a fellow admin.
