<#
.SYNOPSIS  One-page system summary.
.EXAMPLE   .\System-Info.ps1
#>
[CmdletBinding()] param()
$os   = Get-CimInstance Win32_OperatingSystem
$cs   = Get-CimInstance Win32_ComputerSystem
$cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1
$uptime = (Get-Date) - $os.LastBootUpTime

[pscustomobject]@{
    ComputerName = $env:COMPUTERNAME
    OS           = "$($os.Caption) ($($os.Version))"
    Uptime       = '{0}d {1}h {2}m' -f $uptime.Days, $uptime.Hours, $uptime.Minutes
    CPU          = $cpu.Name
    Cores        = $cpu.NumberOfCores
    RAM_GB       = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
    FreeRAM_GB   = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
    Domain       = $cs.Domain
} | Format-List

"--- Disks ---"
Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | Select-Object DeviceID,
    @{n='SizeGB';e={[math]::Round($_.Size/1GB,1)}},
    @{n='FreeGB';e={[math]::Round($_.FreeSpace/1GB,1)}},
    @{n='Free%';e={[math]::Round(100*$_.FreeSpace/$_.Size,1)}} | Format-Table -AutoSize

"--- IP addresses ---"
Get-NetIPAddress -AddressFamily IPv4 | Where-Object InterfaceAlias -notmatch 'Loopback' |
    Select-Object InterfaceAlias, IPAddress, PrefixLength | Format-Table -AutoSize

"--- Top 5 CPU processes ---"
Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 Name, Id, CPU, WorkingSet | Format-Table -AutoSize
