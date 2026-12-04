# 🛡️ SysAdmin Zero to Legendary: Cross-Platform Ops Handbook

![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20Windows-blue?style=for-the-badge)
![Shell](https://img.shields.io/badge/Scripting-Bash%20%7C%20PowerShell-green?style=for-the-badge)
![Focus](https://img.shields.io/badge/Focus-SysAdmin%20%7C%20NetOps%20%7C%20SecOps-red?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)

A practical, production-tested collection of **Linux & Windows scripts, command references, troubleshooting playbooks, hardening guides, and hands-on labs**—structured as a progressive roadmap from **Newbie** to **Legendary Systems Architect**.

---

## 🚀 Interactive Unified Toolkit (`toolkit.sh` & `toolkit.bat`)

Navigate every guide, troubleshooting playbook, lab, and cross-platform script from a single terminal interface that automatically detects your OS (**Linux, WSL, macOS, or Windows**):

- **Linux / macOS / WSL:**
  ```bash
  chmod +x toolkit.sh
  ./toolkit.sh
  ```
- **Windows:** Double-click **`toolkit.bat`** in File Explorer (prompts for optional Administrator elevation and launches `toolkit.sh` automatically).

---

## 🗺️ Progression Roadmap

| Tier | Rank | Focus Areas | Modules |
| :--- | :--- | :--- | :--- |
| **Tier 1** | 🌱 **Newbie** | Terminal navigation, file trees, basic commands, package installs | `00`, `06`, `09` |
| **Tier 2** | 🔧 **Apprentice** | Services, processes, permissions, SSH/WinRM, shell scripting | `03`, `07`, `10` |
| **Tier 3** | 🌐 **Engineer** | Subnetting, DNS, firewalls, LVM/RAID, disk management | `01`, `02`, `04`, `08` |
| **Tier 4** | 🔐 **Architect** | CIS hardening, Docker/Compose, scheduled automation, Ansible | `05`, `11`, `13` |
| **Tier 5** | 🐉 **Legendary Pro** | Kernel tuning, live incident response, root-cause playbooks | `12`, `14` |

---

## 📚 Repository Index

- 🌱 **[00 - Newbie Foundations](./00-newbie-foundations)** — Linux vs. Windows CLI equivalents, directory layouts, essential survival commands.
- 🐧 **[01 - Linux System Administration](./01-linux-system-admin)** — Boot lifecycle, `systemd`, `sysctl` kernel parameters, health audit scripts.
- 🪟 **[02 - Windows System Administration](./02-windows-system-admin)** — Active Directory, GPOs, Event Viewer, Registry, PowerShell diagnostics.
- 💻 **[03 - Bash & PowerShell Scripting](./03-bash-and-powershell-scripting)** — Production templates (`set -euo pipefail`, `[CmdletBinding()]`), log rotation, bulk provisioning.
- 🌐 **[04 - Networking](./04-networking)** — TCP/IP, routing tables, DNS debugging (`dig`, `Resolve-DnsName`), `tcpdump`, firewall rules.
- 🔐 **[05 - Security & Hardening](./05-security-and-hardening)** — CIS baseline hardening, `ufw`/`nftables`, Windows Defender Firewall, Fail2Ban, auditd.
- 📦 **[06 - Package Management](./06-package-management)** — `apt`, `dnf`, `pacman`, `winget`, `choco`, and offline dependency handling.
- ⚙️ **[07 - System Services & Processes](./07-services-and-processes)** — Writing custom `systemd` units, Windows Services, `ps`, `htop`, `lsof`, resource limits.
- 💾 **[08 - Storage & Filesystems](./08-storage-and-filesystems)** — Partitioning (`fdisk`, `parted`), LVM, RAID, ZFS, `fstab`, Windows Storage Spaces.
- 👤 **[09 - Users & Permissions](./09-users-and-permissions)** — `chmod`, `chown`, `setfacl`, `sudoers`, PAM, NTFS ACLs, UAC.
- 🔑 **[10 - SSH & Remote Administration](./10-ssh-and-remote-admin)** — Ed25519 keys, `sshd_config` hardening, port forwarding, jump hosts, WinRM & OpenSSH on Windows.
- 🐳 **[11 - Docker & Containers](./11-docker-and-containers)** — Multi-stage builds, Docker Compose stacks, networking, rootless containers.
- 🔧 **[12 - Troubleshooting Playbooks](./12-troubleshooting-playbooks)** — Step-by-step runbooks for 100% CPU, full disks, exhausted inodes, DNS failures, and crash loops.
- 🤖 **[13 - Automation & IaC](./13-automation-and-iac)** — `cron`, `systemd` timers, Windows Task Scheduler, Ansible playbooks.
- 🧪 **[14 - Practical Labs](./14-practical-labs)** — Hands-on scenarios with broken configurations to diagnose and fix.

---

## ⚠️ Disclaimer
All security hardening and system modification scripts are provided for educational and authorized administrative use. **Always test scripts in a staging VM or lab environment before running in production.**

## 🤝 Contributing
Pull requests with new troubleshooting playbooks, cross-platform scripts, or lab scenarios are welcome!
