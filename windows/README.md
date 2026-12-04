# 🪟 Windows Section

Each topic folder has a `README.md` (notes + commands) and a `scripts/` folder (PowerShell scripts).
Most examples need an **elevated** PowerShell. PowerShell 7 (`pwsh`) is recommended; Windows PowerShell 5.1 works for nearly everything.

| # | Topic | Highlights |
|---|-------|------------|
| 01 | [System administration](01-system-administration/) | Info, tools, SFC/DISM, features |
| 02 | [PowerShell scripting](02-powershell-scripting/) | Objects, pipeline, functions |
| 03 | [Networking](03-networking/) | `Get-Net*`, DNS, firewall, resets |
| 04 | [Security](04-security/) | Defender, BitLocker, RDP, auditing |
| 05 | [Package management](05-package-management/) | winget, Chocolatey, updates |
| 06 | [Services & processes](06-services-processes/) | Services, watchdog, Sysinternals |
| 07 | [Storage & filesystems](07-storage-filesystems/) | Disks, NTFS, robocopy |
| 08 | [Users & permissions](08-users-permissions/) | Local/AD users, icacls |
| 09 | [Remote administration](09-remote-admin/) | WinRM, OpenSSH, RDP |
| 10 | [Troubleshooting](10-troubleshooting/) | Event IDs, repair, common fixes |
| 11 | [Automation](11-automation/) | Task Scheduler, DSC, backups |
| 12 | [Logging & monitoring](12-logging-monitoring/) | Event logs, counters, SIEM |

Allow local scripts once per user: `Set-ExecutionPolicy RemoteSigned -Scope CurrentUser`
