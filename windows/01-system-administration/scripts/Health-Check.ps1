<#
.SYNOPSIS  Warn when CPU, memory, disk or named services cross thresholds.
.PARAMETER Services  Service names that must be running.
.EXAMPLE   .\Health-Check.ps1 -Services Spooler,W32Time
#>
[CmdletBinding()]
param(
    [int]$CpuMax = 85,
    [int]$MemMax = 85,
    [int]$DiskMax = 90,
    [string[]]$Services = @()
)
$warnings = 0
function Ok($m)   { Write-Host "OK:   $m" -ForegroundColor Green }
function Warn($m) { Write-Host "WARN: $m" -ForegroundColor Yellow; $script:warnings++ }

$cpu = [math]::Round((Get-CimInstance Win32_Processor | Measure-Object LoadPercentage -Average).Average)
if ($cpu -ge $CpuMax) { Warn "CPU $cpu% (limit $CpuMax%)" } else { Ok "CPU $cpu%" }

$os = Get-CimInstance Win32_OperatingSystem
$memPct = [math]::Round(100 * ($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / $os.TotalVisibleMemorySize)
if ($memPct -ge $MemMax) { Warn "Memory $memPct% (limit $MemMax%)" } else { Ok "Memory $memPct%" }

Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
    $used = [math]::Round(100 * ($_.Size - $_.FreeSpace) / $_.Size)
    if ($used -ge $DiskMax) { Warn "Disk $($_.DeviceID) $used% (limit $DiskMax%)" } else { Ok "Disk $($_.DeviceID) $used%" }
}

foreach ($s in $Services) {
    $svc = Get-Service -Name $s -ErrorAction SilentlyContinue
    if (-not $svc)                    { Warn "Service $s not found" }
    elseif ($svc.Status -ne 'Running'){ Warn "Service $s is $($svc.Status)" }
    else                              { Ok "Service $s running" }
}
exit [int]($warnings -gt 0)
