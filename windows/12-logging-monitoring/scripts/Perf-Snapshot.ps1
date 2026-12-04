<#
.SYNOPSIS  Take a few samples of CPU, memory and disk counters.
.EXAMPLE   .\Perf-Snapshot.ps1 -Samples 5 -Interval 2
#>
param([int]$Samples = 5, [int]$Interval = 2)
$counters = '\Processor(_Total)\% Processor Time', '\Memory\Available MBytes', '\PhysicalDisk(_Total)\% Disk Time', '\Network Interface(*)\Bytes Total/sec'
Get-Counter -Counter $counters -SampleInterval $Interval -MaxSamples $Samples | ForEach-Object {
    $_.CounterSamples | Where-Object { $_.CookedValue -gt 0 } | Select-Object @{n='Time';e={$_.Timestamp.ToString('HH:mm:ss')}}, Path, @{n='Value';e={[math]::Round($_.CookedValue,1)}}
} | Format-Table -AutoSize

