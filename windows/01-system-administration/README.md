# 🪟 Windows System Administration

## Level: Beginner → Intermediate
Run PowerShell **as Administrator** for admin tasks.

### System information
```powershell
Get-ComputerInfo | Select WindowsProductName, WindowsVersion, OsBuildNumber, CsTotalPhysicalMemory
systeminfo
hostname ; whoami /all
Get-CimInstance Win32_OperatingSystem | Select Caption, LastBootUpTime
(Get-Date) - (Get-CimInstance Win32_OperatingSystem).LastBootUpTime   # uptime
Get-CimInstance Win32_Processor | Select Name, NumberOfCores
Get-PSDrive -PSProvider FileSystem
```

### Handy built-in tools
| Tool | Run | Purpose |
|------|-----|---------|
| Task Manager | `taskmgr` | Processes, performance |
| Services | `services.msc` | Manage services |
| Event Viewer | `eventvwr` | Logs |
| Device Manager | `devmgmt.msc` | Drivers |
| Disk Management | `diskmgmt.msc` | Partitions |
| Computer Management | `compmgmt.msc` | All-in-one |
| Group Policy (local) | `gpedit.msc` | Policies (Pro+) |
| Registry Editor | `regedit` | Registry |
| Resource Monitor | `resmon` | Detailed resource usage |
| System Config | `msconfig` | Boot options |

### Rename, domain, time
```powershell
Rename-Computer -NewName "SRV01" -Restart
Add-Computer -DomainName corp.local -Credential (Get-Credential) -Restart
Set-TimeZone -Id "India Standard Time"
w32tm /resync
```

### System file & image repair
```powershell
sfc /scannow
DISM /Online /Cleanup-Image /RestoreHealth
chkdsk C: /scan
```

### Windows features / roles
```powershell
Get-WindowsOptionalFeature -Online | Where State -eq Enabled
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All
Get-WindowsFeature            # Server only
Install-WindowsFeature Web-Server -IncludeManagementTools
```

### Scripts
- [`scripts/System-Info.ps1`](scripts/System-Info.ps1) - one-page system report
- [`scripts/Health-Check.ps1`](scripts/Health-Check.ps1) - CPU/RAM/disk/service thresholds

### Linux ↔ Windows cheat map
See [`../../cheatsheets/windows-vs-linux.md`](../../cheatsheets/windows-vs-linux.md).
