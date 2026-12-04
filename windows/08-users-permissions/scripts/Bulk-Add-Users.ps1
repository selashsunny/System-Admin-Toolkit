<#
.SYNOPSIS  Create local users from a CSV with columns: Username,FullName,Group
           Each user gets a random temporary password and must change it at next logon.
.EXAMPLE   .\Bulk-Add-Users.ps1 -CsvPath .\users.csv
#>
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath)

function New-TempPassword {
    $chars = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789!@#$%'.ToCharArray()
    -join (1..16 | ForEach-Object { $chars | Get-Random })
}

Import-Csv $CsvPath | ForEach-Object {
    if (Get-LocalUser -Name $_.Username -ErrorAction SilentlyContinue) { "skip: $($_.Username) exists"; return }
    $plain = New-TempPassword
    if ($PSCmdlet.ShouldProcess($_.Username, 'Create local user')) {
        New-LocalUser -Name $_.Username -FullName $_.FullName -Password (ConvertTo-SecureString $plain -AsPlainText -Force) | Out-Null
        if (-not (Get-LocalGroup -Name $_.Group -ErrorAction SilentlyContinue)) { New-LocalGroup -Name $_.Group | Out-Null }
        Add-LocalGroupMember -Group $_.Group -Member $_.Username
        net user $_.Username /logonpasswordchg:yes | Out-Null
        "created: $($_.Username)  temp-password: $plain"
    }
}
