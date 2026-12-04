<#
.SYNOPSIS  Mirror a folder with robocopy and keep a dated log. Use -WhatIf equivalent: -Preview.
.EXAMPLE   .\Backup-Robocopy.ps1 -Source D:\Data -Destination E:\Backup\Data
.NOTE      /MIR deletes files in Destination that no longer exist in Source.
#>
param(
    [Parameter(Mandatory)][string]$Source,
    [Parameter(Mandatory)][string]$Destination,
    [string]$LogDir = "$env:ProgramData\BackupLogs",
    [switch]$Preview
)
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$log = Join-Path $LogDir ("robocopy-{0:yyyyMMdd-HHmmss}.log" -f (Get-Date))
$flags = @('/MIR','/R:2','/W:5','/FFT','/XJ','/NP',"/LOG:$log")
if ($Preview) { $flags += '/L' }
robocopy $Source $Destination @flags
# robocopy exit codes < 8 mean success
if ($LASTEXITCODE -ge 8) { Write-Error "Robocopy failed with code $LASTEXITCODE. See $log"; exit $LASTEXITCODE }
"Backup finished (code $LASTEXITCODE). Log: $log"
