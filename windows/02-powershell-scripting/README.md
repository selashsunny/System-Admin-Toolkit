# 💻 PowerShell Scripting

## Level: Beginner → Advanced

### Core idea: everything is an object
```powershell
Get-Process | Where-Object CPU -gt 100 | Sort-Object CPU -Descending | Select-Object -First 5 Name, CPU
```
Cmdlets are **Verb-Noun**: `Get-Service`, `Set-Item`, `New-Item`, `Remove-Item`, `Start-Process`.

### Learn by discovering
```powershell
Get-Command *service*
Get-Help Get-Service -Examples
Get-Member -InputObject (Get-Date)
Get-Process | Get-Member
Update-Help
```

### Variables, arrays, hashtables
```powershell
$name = "World"; "Hello, $name"
$arr = 1,2,3; $arr[0]; $arr.Count
$h = @{ ssh = 22; http = 80 }; $h['ssh']
```

### Conditionals & loops
```powershell
if (Test-Path C:\Windows) { "exists" } elseif ($x) { } else { "no" }
foreach ($f in Get-ChildItem *.log) { Compress-Archive $f "$($f.BaseName).zip" }
1..5 | ForEach-Object { $_ * 2 }
while ($true) { Start-Sleep 5; break }
switch ($env:COMPUTERNAME) { 'SRV01' { 'prod' } default { 'other' } }
```
Operators: `-eq -ne -gt -lt -like -match -contains -in -and -or -not`.

### Functions with parameters
```powershell
function Get-DiskFree {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Drive, [int]$Threshold = 10)
    $d = Get-PSDrive $Drive
    [pscustomobject]@{ Drive=$Drive; FreeGB=[math]::Round($d.Free/1GB,1); Low=($d.Free/1GB -lt $Threshold) }
}
```

### Error handling
```powershell
try { Get-Item C:\nope -ErrorAction Stop }
catch { Write-Warning $_.Exception.Message }
finally { "cleanup" }
```

### Files, CSV, JSON, web
```powershell
Get-Content app.log -Tail 20 -Wait
Import-Csv users.csv | ForEach-Object { $_.Name }
Get-Process | Export-Csv procs.csv -NoTypeInformation
Get-Content cfg.json -Raw | ConvertFrom-Json
Invoke-RestMethod https://api.github.com/repos/PowerShell/PowerShell
Select-String -Path *.log -Pattern "error"
```

### Execution policy
```powershell
Get-ExecutionPolicy
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Best practices
- `Set-StrictMode -Version Latest`, `$ErrorActionPreference = 'Stop'`
- Use `-WhatIf` / `-Confirm` for destructive actions (`SupportsShouldProcess`)
- Comment-based help, parameter validation, `PSScriptAnalyzer`, `Pester` tests
- Prefer PowerShell 7 (`pwsh`) for cross-platform work

### Scripts
- [`scripts/Bulk-Rename.ps1`](scripts/Bulk-Rename.ps1) - rename files with `-WhatIf`
- [`scripts/Log-Analyzer.ps1`](scripts/Log-Analyzer.ps1) - summarize a text/IIS log
- [`../../templates/script-template.ps1`](../../templates/script-template.ps1)
