# ⚙️ Windows Services & Processes

## Level: Beginner → Intermediate

### Services
```powershell
Get-Service | Where Status -eq Running
Get-Service -Name Spooler | Format-List *
Start-Service Spooler ; Stop-Service Spooler ; Restart-Service Spooler
Set-Service -Name Spooler -StartupType Automatic     # Automatic | Manual | Disabled
Get-Service | Where { $_.StartType -eq 'Automatic' -and $_.Status -ne 'Running' }
Get-Service Spooler -DependentServices
sc.exe query Spooler ; sc.exe qc Spooler
```
Create a service from any executable:
```powershell
New-Service -Name "MyApp" -BinaryPathName "C:\Apps\myapp.exe" -DisplayName "My App" -StartupType Automatic
```
For apps that aren't real services use **NSSM** or Task Scheduler "At startup".

Auto-restart on failure:
```powershell
sc.exe failure Spooler reset= 86400 actions= restart/5000/restart/5000/restart/5000
```

### Processes
```powershell
Get-Process | Sort CPU -Descending | Select -First 10
Get-Process -Name chrome | Measure-Object WorkingSet -Sum
Stop-Process -Name notepad -Force ; Stop-Process -Id 1234
Start-Process notepad -Verb RunAs               # elevated
Wait-Process -Name setup
taskkill /IM app.exe /F ; tasklist /svc
```
Priority: `(Get-Process app).PriorityClass = 'BelowNormal'`

### Understand svchost
```powershell
tasklist /svc /fi "imagename eq svchost.exe"
Get-CimInstance Win32_Service | Where State -eq Running | Select Name, ProcessId, PathName
```

### Deeper tools (Sysinternals)
Process Explorer, Process Monitor, Autoruns, TCPView, PsExec: https://learn.microsoft.com/sysinternals

### Linux ↔ Windows
| Linux | Windows |
|-------|---------|
| `systemctl status x` | `Get-Service x` |
| `systemctl restart x` | `Restart-Service x` |
| `ps aux` | `Get-Process` / `tasklist` |
| `kill -9 PID` | `Stop-Process -Id PID -Force` |
| `top` | Task Manager / `Get-Process \| sort CPU -desc` |

### Scripts
- [`scripts/Service-Watchdog.ps1`](scripts/Service-Watchdog.ps1) - restart stopped services, log events
- [`scripts/Top-Processes.ps1`](scripts/Top-Processes.ps1) - top CPU/memory consumers
