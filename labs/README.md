# 🧪 Practical Labs

Hands-on exercises. Each lab has: **goal · time · steps · verify · cleanup · challenge**.
Always practise in a VM or container, never on production.

## Lab environment options
| Option | Command / setup |
|--------|-----------------|
| **Multipass** (Ubuntu VMs, easy) | `multipass launch 24.04 --name lab1` → `multipass shell lab1` |
| **VirtualBox / VMware / Hyper-V** | Install Ubuntu Server / Rocky Linux / Windows Server eval ISO |
| **Docker** (quick throwaway) | `docker run -it --rm ubuntu:24.04 bash` |
| **WSL2** (Linux on Windows) | `wsl --install -d Ubuntu` |
| **Vagrant** | `vagrant init ubuntu/jammy64 && vagrant up` |
| **Cloud free tier** | AWS / Azure / GCP / Oracle small VM |

## Lab list
### 🟢 Beginner
| Lab | Topic |
|-----|-------|
| [01 First steps in Linux](lab-01-linux-first-steps.md) | Navigation, files, help |
| [02 Users & permissions](lab-02-users-permissions.md) | Shared team directory |
| [03 Package management & services](lab-03-packages-services.md) | Install and run Nginx |
| [04 Bash scripting](lab-04-bash-scripting.md) | Write a backup script |

### 🟡 Intermediate
| Lab | Topic |
|-----|-------|
| [05 SSH keys & hardening](lab-05-ssh-hardening.md) | Key login, disable passwords |
| [06 Networking & firewall](lab-06-networking-firewall.md) | Static IP, UFW, tcpdump |
| [07 Storage with LVM](lab-07-lvm-storage.md) | Disks, LVM, grow online |
| [08 Automate with cron & timers](lab-08-automation.md) | Scheduled backup + alert |
| [09 Docker app stack](lab-09-docker-stack.md) | Compose web + db |
| [10 Windows PowerShell admin](lab-10-windows-powershell.md) | Services, users, reports |

### 🔴 Advanced
| Lab | Topic |
|-----|-------|
| [11 Troubleshooting challenges](lab-11-troubleshooting-challenges.md) | Break & fix scenarios |
| [12 Security audit & hardening](lab-12-security-audit.md) | Lynis, fail2ban, auditd |
| [13 Ansible fleet management](lab-13-ansible.md) | Configure 2+ servers |
| [14 Capstone project](lab-14-capstone.md) | Build a secure monitored web server |
