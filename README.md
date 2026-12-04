<div align="center">

# 🛠️ SysAdmin Toolkit

**A practical collection of Linux & Windows scripts, commands, notes, troubleshooting guides and hands-on labs
for system administration, networking, security and automation.**

*From absolute beginner to seasoned pro.*

![Linux](https://img.shields.io/badge/Linux-Bash-FCC624?logo=linux&logoColor=black)
![Windows](https://img.shields.io/badge/Windows-PowerShell-0078D6?logo=windows&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Containers-2496ED?logo=docker&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)
![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen)

</div>

---

## 📖 Table of Contents
- [About](#-about)
- [One-command launcher](#%EF%B8%8F-one-command-launcher-recommended)
- [Quick start](#-quick-start)
- [Repository structure](#-repository-structure)
- [Topics covered](#-topics-covered)
- [Learning path](#-learning-path)
- [Hands-on labs](#-hands-on-labs)
- [Cheat sheets](#-cheat-sheets)
- [Safety notes](#%EF%B8%8F-safety-notes)
- [Contributing](#-contributing)
- [License](#-license)

## 🎯 About
This repository is a working admin's notebook turned into a toolkit:

- **Notes** - concise "what it is → command → example → gotcha" explanations
- **Scripts** - tested, commented, safe-by-default Bash and PowerShell scripts
- **Troubleshooting guides** - symptom → evidence → cause → fix
- **Labs** - break/fix and build exercises you can run in a VM
- **Cheat sheets** - Linux, Windows↔Linux mapping, ports, Git

It is designed for **students, help-desk staff, junior sysadmins, DevOps/SRE engineers, and anyone preparing for RHCSA / LPIC / Linux+ / Microsoft admin exams**.

## 🖥️ One-command launcher (recommended)
Everything in this repo is reachable from a single menu - no need to remember paths.

| Your system | Start it with |
|-------------|---------------|
| 🐧 Linux / WSL | `./toolkit.sh` |
| 🪟 Windows | double-click **`toolkit.bat`** (needs [Git for Windows](https://git-scm.com): `winget install Git.Git`) |

```text
Main menu
   1) Linux toolkit    - 14 topics: notes + Bash scripts
   2) Windows toolkit  - 12 topics: notes + PowerShell scripts
   3) Quick actions    - health, network, security, disk checks
   4) Hands-on labs    5) Cheat sheets    6) Learning path & docs
   7) Search the whole repo    8) Platform info    9) Update    10) Help
```
- **Auto-detects your OS** and only offers to run what works there (Bash on Linux/WSL, PowerShell on Windows); everything else is still readable.
- Shows what a script does, then the exact command, then asks **before running**.
- Offers `sudo` for scripts that need root, and `-WhatIf` previews for PowerShell scripts that support it.
- Logs every run to `~/.sysadmin-toolkit.log`.
- For admin-only Windows scripts: right-click `toolkit.bat` → *Run as administrator*.

## 🚀 Quick start
```bash
git clone https://github.com/<your-username>/sysadmin-toolkit.git
cd sysadmin-toolkit

# Easiest: use the interactive launcher
chmod +x toolkit.sh && ./toolkit.sh

# Or run a script directly: read it first, then run
less linux/01-system-administration/scripts/system-info.sh
chmod +x linux/01-system-administration/scripts/*.sh
./linux/01-system-administration/scripts/system-info.sh
```
```powershell
# Windows (PowerShell)
git clone https://github.com/<your-username>/sysadmin-toolkit.git
cd sysadmin-toolkit
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
.\windows\01-system-administration\scripts\System-Info.ps1
```
> 💡 **Tip:** use a VM, WSL2, or Docker for experiments - see [labs/README.md](labs/README.md#lab-environment-options).

## 🗂️ Repository structure
```text
sysadmin-toolkit/
├── README.md
├── toolkit.sh                  # interactive launcher (Linux / WSL / Git Bash)
├── toolkit.bat                 # double-click launcher for Windows
├── LICENSE
├── CONTRIBUTING.md
├── linux/                      # 14 topic folders (notes + scripts)
│   ├── 01-system-administration/
│   ├── 02-bash-scripting/
│   ├── 03-networking/
│   ├── 04-security/
│   ├── 05-package-management/
│   ├── 06-services-processes/
│   ├── 07-storage-filesystems/
│   ├── 08-users-permissions/
│   ├── 09-ssh-remote-admin/
│   ├── 10-docker-containers/
│   ├── 11-troubleshooting/
│   ├── 12-automation/
│   ├── 13-logging-monitoring/
│   └── 14-web-servers/
├── windows/                    # 12 topic folders (notes + PowerShell)
├── labs/                       # 14 hands-on labs (beginner → capstone)
├── cheatsheets/
├── templates/                  # Bash & PowerShell script templates
└── docs/                       # learning path, style guide, incident template
```

## 📚 Topics covered

| Topic | 🐧 Linux | 🪟 Windows |
|-------|---------|-----------|
| System administration | [01](linux/01-system-administration/) | [01](windows/01-system-administration/) |
| Shell scripting | [Bash](linux/02-bash-scripting/) | [PowerShell](windows/02-powershell-scripting/) |
| Networking | [03](linux/03-networking/) | [03](windows/03-networking/) |
| Security & hardening | [04](linux/04-security/) | [04](windows/04-security/) |
| Package management | [05](linux/05-package-management/) | [05](windows/05-package-management/) |
| Services & processes | [06](linux/06-services-processes/) | [06](windows/06-services-processes/) |
| Storage & filesystems | [07](linux/07-storage-filesystems/) | [07](windows/07-storage-filesystems/) |
| Users & permissions | [08](linux/08-users-permissions/) | [08](windows/08-users-permissions/) |
| SSH & remote administration | [09](linux/09-ssh-remote-admin/) | [09](windows/09-remote-admin/) |
| Docker & containers | [10](linux/10-docker-containers/) | - (see Docker section; works on Windows too) |
| Troubleshooting | [11](linux/11-troubleshooting/) | [10](windows/10-troubleshooting/) |
| Automation | [12](linux/12-automation/) | [11](windows/11-automation/) |
| Logging & monitoring | [13](linux/13-logging-monitoring/) | [12](windows/12-logging-monitoring/) |
| Web servers, TLS, databases | [14](linux/14-web-servers/) | - |

### ⭐ Featured scripts
| Script | What it does |
|--------|--------------|
| [`health-check.sh`](linux/01-system-administration/scripts/health-check.sh) / [`Health-Check.ps1`](windows/01-system-administration/scripts/Health-Check.ps1) | CPU, RAM, disk, service thresholds |
| [`net-diagnose.sh`](linux/03-networking/scripts/net-diagnose.sh) / [`Net-Diagnose.ps1`](windows/03-networking/scripts/Net-Diagnose.ps1) | Layered network diagnosis |
| [`security-audit.sh`](linux/04-security/scripts/security-audit.sh) / [`Security-Audit.ps1`](windows/04-security/scripts/Security-Audit.ps1) | Read-only security review |
| [`backup-rsync.sh`](linux/07-storage-filesystems/scripts/backup-rsync.sh) / [`Backup-Robocopy.ps1`](windows/07-storage-filesystems/scripts/Backup-Robocopy.ps1) | Snapshot / mirror backups |
| [`new-server-setup.sh`](linux/12-automation/scripts/new-server-setup.sh) / [`New-Workstation-Setup.ps1`](windows/11-automation/scripts/New-Workstation-Setup.ps1) | Baseline setup |
| [`collect-diagnostics.sh`](linux/11-troubleshooting/scripts/collect-diagnostics.sh) / [`Collect-Diagnostics.ps1`](windows/10-troubleshooting/scripts/Collect-Diagnostics.ps1) | Bundle logs for support |
| [`cert-expiry-check.sh`](linux/14-web-servers/scripts/cert-expiry-check.sh) | TLS certificate expiry monitor |

## 🗺️ Learning path
New here? Follow the [**Noob → Pro roadmap**](docs/learning-path.md):

1. 🟢 **Foundations** - commands, users, packages
2. 🟢 **Scripting & services**
3. 🟡 **Networking, storage, SSH**
4. 🟡 **Automation, Docker, web, logging**
5. 🔴 **Security, troubleshooting, fleet management, capstone**

## 🧪 Hands-on labs
Fourteen labs in [`labs/`](labs/) - including **break & fix** troubleshooting challenges, LVM, SSH hardening, Docker stacks, Ansible, a PowerShell admin lab and a **capstone** project.

## 📋 Cheat sheets
- [Linux commands](cheatsheets/linux-commands.md)
- [Windows ↔ Linux command map](cheatsheets/windows-vs-linux.md)
- [Ports & protocols](cheatsheets/networking-ports.md)
- [Git for admins](cheatsheets/git-for-admins.md)

## ⚠️ Safety notes
- **Read every script before running it.** Understand what it changes.
- Test in a **VM or lab first**; take snapshots/backups.
- Scripts marked *READ-ONLY* only report; others ask for confirmation or support dry-run (`-WhatIf`, `--apply`).
- Commands that **erase data** (partitioning, `mkfs`, `rm -rf`, `Format-Volume`) are flagged with ⚠️.
- Only scan or test systems **you own or have written permission** to assess.
- Never commit passwords, keys or real company data.

## 🤝 Contributing
Contributions are welcome! Read [CONTRIBUTING.md](CONTRIBUTING.md) and the [script style guide](docs/script-style-guide.md).
Ideas: more distro-specific notes (Rocky/Arch), Kubernetes, Terraform, Active Directory, Windows Server roles, more labs.

## 📄 License
Released under the [MIT License](LICENSE). Use at your own risk.

---
<div align="center">⭐ If this helped you, please star the repo and share it!</div>
