<#
.SYNOPSIS  READ-ONLY quick security review. Run as Administrator.
.EXAMPLE   .\Security-Audit.ps1
#>
#Requires -RunAsAdministrator
function H($t) { "`n=== $t ===" }

H 'Defender'
Get-MpComputerStatus | Select-Object AMServiceEnabled, RealTimeProtectionEnabled, AntivirusSignatureLastUpdated | Format-List
H 'Firewall profiles'
Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction | Format-Table -AutoSize
H 'BitLocker'
try { Get-BitLockerVolume | Select-Object MountPoint, VolumeStatus, ProtectionStatus | Format-Table -AutoSize } catch { 'BitLocker not available' }
H 'SMBv1'
(Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol -ErrorAction SilentlyContinue).State
H 'Local administrators'
Get-LocalGroupMember -Group Administrators | Select-Object Name, ObjectClass | Format-Table -AutoSize
H 'Local users'
Get-LocalUser | Select-Object Name, Enabled, PasswordRequired, LastLogon | Format-Table -AutoSize
H 'Listening ports'
Get-NetTCPConnection -State Listen | Sort-Object LocalPort |
    Select-Object LocalAddress, LocalPort, @{n='Process';e={(Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).ProcessName}} | Format-Table -AutoSize
H 'RDP enabled? (0 = yes)'
(Get-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server').fDenyTSConnections
H 'Pending reboot / recent hotfixes'
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 5 HotFixID, InstalledOn | Format-Table -AutoSize
H 'Non-disabled scheduled tasks (non-Microsoft)'
Get-ScheduledTask | Where-Object { $_.State -ne 'Disabled' -and $_.TaskPath -notlike '\Microsoft\*' } | Select-Object TaskName, TaskPath | Format-Table -AutoSize
