# 🤖 Windows Automation

## Level: Intermediate → Pro

### Task Scheduler (like cron)
```powershell
$action  = New-ScheduledTaskAction -Execute 'pwsh.exe' -Argument '-NoProfile -File C:\Scripts\Backup.ps1'
$trigger = New-ScheduledTaskTrigger -Daily -At 2:30am
$principal = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 5)
Register-ScheduledTask -TaskName 'NightlyBackup' -Action $action -Trigger $trigger -Principal $principal -Settings $settings
Get-ScheduledTask NightlyBackup | Get-ScheduledTaskInfo
Start-ScheduledTask NightlyBackup
Unregister-ScheduledTask NightlyBackup -Confirm:$false
```
Helper: [`scripts/Register-DailyTask.ps1`](scripts/Register-DailyTask.ps1)

### Other triggers
At startup (`-AtStartup`), at logon (`-AtLogOn`), repeating (`-RepetitionInterval`), on events (via Event Viewer → "Attach task to this event").

### File watcher
```powershell
$w = New-Object IO.FileSystemWatcher 'C:\Inbox', '*.csv'
Register-ObjectEvent $w Created -Action { "New file: $($Event.SourceEventArgs.FullPath)" | Out-File C:\logs\watch.log -Append }
```

### Configuration management
- **DSC** (Desired State Configuration) - declarative config
- **Ansible** can manage Windows via WinRM
- **Intune / SCCM / GPO** for fleets
- **Chocolatey / winget import** for app baselines
- **Pester** for testing scripts, **PSScriptAnalyzer** for linting

### Sending alerts
```powershell
Invoke-RestMethod -Uri $env:ALERT_WEBHOOK -Method Post -ContentType 'application/json' -Body (@{text="Disk low on $env:COMPUTERNAME"} | ConvertTo-Json)
Send-MailMessage ...   # deprecated; prefer webhooks or MailKit
```

### Principles
Idempotent · logged · alerting · tested in a lab · in Git · least-privilege service accounts (gMSA where possible) · secrets in a vault (`SecretManagement` module), never in scripts.

### Scripts
- [`scripts/Register-DailyTask.ps1`](scripts/Register-DailyTask.ps1)
- [`scripts/Backup-WithRotation.ps1`](scripts/Backup-WithRotation.ps1)
- [`scripts/Cleanup-OldFiles.ps1`](scripts/Cleanup-OldFiles.ps1)
- [`scripts/New-Workstation-Setup.ps1`](scripts/New-Workstation-Setup.ps1)
