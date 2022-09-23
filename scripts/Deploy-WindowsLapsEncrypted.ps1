<#
.SYNOPSIS
    Prepares Active Directory for native Windows LAPS with encrypted password storage.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string[]]$TargetOuDistinguishedNames,
    [Parameter(Mandatory)] [string]$PasswordReaderGroup = 'SG-Tier1-LAPS-Readers'
)

$ErrorActionPreference = 'Stop'
Import-Module LAPS, ActiveDirectory

Write-Host "[1/3] Updating AD Schema for native Windows LAPS..." -ForegroundColor Cyan
Update-LapsADSchema -Confirm:$false

foreach ($ou in $TargetOuDistinguishedNames) {
    Write-Host "[2/3] Granting computer self-write permissions on $ou..." -ForegroundColor Cyan
    Set-LapsADComputerSelfPermission -Identity $ou | Out-Null

    Write-Host "[3/3] Granting encrypted password read to $PasswordReaderGroup on $ou..." -ForegroundColor Cyan
    Set-LapsADReadPasswordPermission -Identity $ou -AllowedPrincipals @($PasswordReaderGroup) | Out-Null
}
Write-Host "Native Windows LAPS AD prerequisites configured cleanly." -ForegroundColor Green
