# 🔧 Windows Troubleshooting

## Method
Define symptom → gather evidence (Event Viewer, Reliability Monitor) → change **one** thing → verify → document.

## First-look commands
```powershell
Get-WinEvent -FilterHashtable @{LogName='System'; Level=1,2; StartTime=(Get-Date).AddHours(-24)} | Select -First 20 TimeCreated, Id, ProviderName, Message
Get-WinEvent -FilterHashtable @{LogName='Application'; Level=2; StartTime=(Get-Date).AddHours(-24)} | Select -First 20
perfmon /rel                    # Reliability Monitor
Get-Service | Where { $_.StartType -eq 'Automatic' -and $_.Status -ne 'Running' }
```
Useful Event IDs: **41** (unexpected shutdown), **6008**, **7000/7001/7034** (service failures), **1000** (app crash), **4625** (failed logon), **4740** (lockout), **7045** (new service).

## Repair toolkit
```powershell
sfc /scannow
DISM /Online /Cleanup-Image /CheckHealth
DISM /Online /Cleanup-Image /RestoreHealth
chkdsk C: /scan
Get-HotFix | Sort InstalledOn -desc | Select -First 10      # recent updates (uninstall culprit)
```

## Common problems
| Problem | Steps |
|---------|-------|
| **Slow PC** | Task Manager → Startup apps; `Get-Process \| sort CPU -desc`; disk 100% → Defender scan/indexing/SMART; low RAM → add RAM |
| **No network** | `ipconfig /all` → ping gateway → ping 1.1.1.1 → `nslookup`; reset: `netsh winsock reset; netsh int ip reset` |
| **Can't reach share** | `Test-NetConnection srv -Port 445`, creds `cmdkey /list`, `net use * /delete` |
| **Windows Update stuck** | Stop services `wuauserv, bits`, rename `C:\Windows\SoftwareDistribution`, restart services, `DISM /RestoreHealth` |
| **Blue screen (BSOD)** | Note stop code; `C:\Windows\Minidump`; analyze with WinDbg/BlueScreenView; update drivers; `sfc`/`DISM` |
| **Won't boot** | WinRE → Startup Repair; `bootrec /fixmbr /fixboot /rebuildbcd`; System Restore; `chkdsk` |
| **Profile corrupt** | Log in as other admin, create new profile, copy data |
| **App crashes** | Event ID 1000 faulting module, repair/reinstall, VC++ runtimes, run as admin |
| **Account locked out** | `Get-ADUser x -Properties LockedOut`; find source via Event 4740 on the DC |
| **Time/auth errors** | `w32tm /query /status`, `w32tm /resync`; Kerberos needs <5 min skew |
| **DNS problems** | `ipconfig /flushdns`, `Resolve-DnsName name -Server x`, check adapter DNS |
| **Disk full** | See [Disk-Report](../07-storage-filesystems/scripts/Disk-Report.ps1), `cleanmgr`, DISM component cleanup |
| **GPO not applying** | `gpresult /r`, `gpupdate /force`, check OU/filtering/replication |

## Reset Windows Update components
See [`scripts/Reset-WindowsUpdate.ps1`](scripts/Reset-WindowsUpdate.ps1).

## Script
- [`scripts/Collect-Diagnostics.ps1`](scripts/Collect-Diagnostics.ps1) - bundle system state and logs into a zip
