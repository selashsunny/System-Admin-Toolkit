<#
.SYNOPSIS
    Starting point for new PowerShell scripts.
.DESCRIPTION
    Shows parameters, error handling, logging and help.
.PARAMETER Name
    Example input value.
.EXAMPLE
    .\script-template.ps1 -Name "Server01" -Verbose
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0)]
    [ValidateNotNullOrEmpty()]
    [string]$Name
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Write-Log {
    param([string]$Message, [ValidateSet('INFO','WARN','ERROR')][string]$Level = 'INFO')
    '{0} [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Level, $Message
}

try {
    Write-Log "Starting for $Name"
    if ($PSCmdlet.ShouldProcess($Name, 'Do the thing')) {
        Write-Verbose 'Doing the thing...'
    }
    Write-Log 'Done'
}
catch {
    Write-Log $_.Exception.Message 'ERROR'
    exit 1
}
