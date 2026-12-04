<#
.SYNOPSIS  Run a script block on many servers (list in a text file) and show results.
.EXAMPLE   .\Run-OnServers.ps1 -ServerList .\servers.txt -ScriptBlock { Get-Service W32Time | Select Status }
#>
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$ServerList,
    [Parameter(Mandatory)][scriptblock]$ScriptBlock,
    [pscredential]$Credential
)
$servers = Get-Content $ServerList | Where-Object { $_ -and $_ -notmatch '^\s*#' }
$params = @{ ComputerName = $servers; ScriptBlock = $ScriptBlock; ErrorAction = 'SilentlyContinue'; ErrorVariable = 'errs'; ThrottleLimit = 16 }
if ($Credential) { $params.Credential = $Credential }
Invoke-Command @params | Sort-Object PSComputerName | Format-Table -AutoSize
if ($errs) { "`nFailed hosts:"; $errs | ForEach-Object { "  $($_.TargetObject): $($_.Exception.Message)" } }
