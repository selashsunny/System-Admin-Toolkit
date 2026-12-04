# 🌐 Windows Networking

## Level: Beginner → Advanced

### Configuration
```powershell
ipconfig /all
Get-NetIPConfiguration
Get-NetAdapter
Get-NetRoute -AddressFamily IPv4
Get-DnsClientServerAddress
```
Static IP:
```powershell
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 192.168.1.50 -PrefixLength 24 -DefaultGateway 192.168.1.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 1.1.1.1,8.8.8.8
```
Back to DHCP: `Set-NetIPInterface -InterfaceAlias "Ethernet" -Dhcp Enabled; Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ResetServerAddresses`

### Test connectivity
```powershell
ping 8.8.8.8
Test-Connection 8.8.8.8 -Count 4
Test-NetConnection example.com -Port 443        # TCP port test
Test-NetConnection example.com -TraceRoute
tracert example.com ; pathping example.com
```

### DNS
```powershell
Resolve-DnsName example.com
Resolve-DnsName example.com -Type MX -Server 1.1.1.1
ipconfig /flushdns ; ipconfig /displaydns
Clear-DnsClientCache
```

### Connections & ports (like `ss`/`netstat`)
```powershell
Get-NetTCPConnection -State Listen | Sort-Object LocalPort
Get-NetTCPConnection | Where-Object State -eq Established | Select-Object -First 10
netstat -ano | findstr :80
Get-Process -Id (Get-NetTCPConnection -LocalPort 80).OwningProcess
```

### Windows Defender Firewall
```powershell
Get-NetFirewallProfile | Select Name, Enabled
New-NetFirewallRule -DisplayName "Allow HTTP" -Direction Inbound -Protocol TCP -LocalPort 80 -Action Allow
Get-NetFirewallRule -Enabled True -Direction Inbound | Select DisplayName, Profile
Disable-NetFirewallRule -DisplayName "Allow HTTP"
```

### Reset network stack (when things are weird)
```powershell
netsh winsock reset
netsh int ip reset
ipconfig /release ; ipconfig /renew ; ipconfig /flushdns
# then reboot
```

### Wi-Fi & shares
```powershell
netsh wlan show profiles
netsh wlan show interfaces
Get-SmbShare ; New-SmbShare -Name Data -Path D:\Data -FullAccess "DOMAIN\Admins"
net use Z: \\server\share
```

### Scripts
- [`scripts/Net-Diagnose.ps1`](scripts/Net-Diagnose.ps1) - layered diagnosis
- [`scripts/Port-Check.ps1`](scripts/Port-Check.ps1) - test host:port pairs
- [`scripts/Ping-Sweep.ps1`](scripts/Ping-Sweep.ps1) - find live hosts on a subnet you own
