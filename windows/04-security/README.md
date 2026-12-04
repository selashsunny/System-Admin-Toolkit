# 🔐 Windows Security & Hardening

## Level: Intermediate → Pro

### Baseline checklist
- [ ] Windows Update current; automatic updates on
- [ ] Defender / EDR active and updated
- [ ] Firewall enabled on all profiles
- [ ] BitLocker on system drives
- [ ] Local admin accounts minimized; LAPS for unique local admin passwords
- [ ] SMBv1 disabled; RDP restricted (NLA, VPN/allow-list, MFA)
- [ ] Audit logging enabled and forwarded
- [ ] Regular, tested backups (offline/immutable copy)

### Defender
```powershell
Get-MpComputerStatus | Select AMServiceEnabled, RealTimeProtectionEnabled, AntivirusSignatureLastUpdated
Update-MpSignature
Start-MpScan -ScanType QuickScan
Get-MpThreatDetection
```

### Firewall & services
```powershell
Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled True
Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol
Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol
```

### BitLocker
```powershell
Get-BitLockerVolume
Enable-BitLocker -MountPoint C: -EncryptionMethod XtsAes256 -UsedSpaceOnly -RecoveryPasswordProtector
```
Store the recovery key safely (AD / Entra ID / vault).

### RDP safety
```powershell
# Require Network Level Authentication
Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name UserAuthentication -Value 1
# Restrict by IP
Set-NetFirewallRule -DisplayName "Remote Desktop*" -RemoteAddress 10.0.0.0/24
```

### Audit & investigate
```powershell
# Failed logons (Event ID 4625), successful (4624), account lockout (4740), new service (7045)
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625; StartTime=(Get-Date).AddDays(-1)} | Select -First 20 TimeCreated, Message
Get-LocalGroupMember Administrators
Get-ScheduledTask | Where State -ne Disabled | Select TaskName, TaskPath
Get-CimInstance Win32_StartupCommand | Select Name, Command, Location
Get-NetTCPConnection -State Listen
```

### Policies
`secpol.msc` (local security policy), `gpedit.msc`, `gpresult /r`, `gpupdate /force`. In domains, use GPO and Microsoft Security Baselines / CIS Benchmarks.

### Scripts
- [`scripts/Security-Audit.ps1`](scripts/Security-Audit.ps1) - read-only quick audit
- [`scripts/Failed-Logons.ps1`](scripts/Failed-Logons.ps1) - summarize failed logons by account/IP
