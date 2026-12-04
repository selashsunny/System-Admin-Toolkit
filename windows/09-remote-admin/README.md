# 🔑 Windows Remote Administration

## Level: Intermediate → Pro

### PowerShell Remoting (WinRM)
```powershell
Enable-PSRemoting -Force                        # on the target
Set-Item WSMan:\localhost\Client\TrustedHosts -Value "10.0.0.5" -Force   # workgroup only
Test-WSMan server01
Enter-PSSession -ComputerName server01 -Credential (Get-Credential)
Invoke-Command -ComputerName srv1,srv2 -ScriptBlock { Get-Service W32Time }
$s = New-PSSession srv1 ; Copy-Item .\file.txt -Destination C:\Temp -ToSession $s
```

### OpenSSH on Windows (same workflow as Linux)
```powershell
Get-WindowsCapability -Online | Where Name -like 'OpenSSH*'
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
Start-Service sshd ; Set-Service sshd -StartupType Automatic
New-NetFirewallRule -Name sshd -DisplayName 'OpenSSH Server' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22
ssh user@winhost
```
Config: `C:\ProgramData\ssh\sshd_config`. Admin keys go in `C:\ProgramData\ssh\administrators_authorized_keys`.

### Remote Desktop
```powershell
Set-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server' -Name fDenyTSConnections -Value 0
Enable-NetFirewallRule -DisplayGroup "Remote Desktop"
mstsc /v:server01
```
Secure it: NLA on, strong passwords/MFA, no direct internet exposure (use VPN/RD Gateway).

### Remote management tools
`compmgmt.msc` → "Connect to another computer", **Windows Admin Center** (browser-based), RSAT, `psexec` (Sysinternals), `winrs`.

### Remote queries without PS remoting
```powershell
Get-CimInstance Win32_OperatingSystem -ComputerName srv1
Get-Service -ComputerName srv1
Get-WinEvent -ComputerName srv1 -FilterHashtable @{LogName='System'; Level=2; StartTime=(Get-Date).AddHours(-6)}
```

### Troubleshooting
| Issue | Try |
|-------|-----|
| "WinRM cannot process the request" | `winrm quickconfig`, firewall 5985/5986, TrustedHosts |
| Access denied | Local admin / Remote Management Users group, UAC remote restrictions |
| Double-hop auth fails | CredSSP / Kerberos delegation / pass creds explicitly |
| RDP can't connect | Firewall 3389, service `TermService`, NLA mismatch |

### Scripts
- [`scripts/Run-OnServers.ps1`](scripts/Run-OnServers.ps1) - run a command on many servers in parallel
- [`scripts/Enable-RemoteManagement.ps1`](scripts/Enable-RemoteManagement.ps1) - prepare a host for remoting + RDP
