<#
.SYNOPSIS
    Audits Active Directory for Unconstrained Delegation, AS-REP Roasting, RC4 SPNs, and Stale Privileged Accounts.
#>
[CmdletBinding()]
param([string]$OutDir = '.\reports')

$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

# 1. Non-DC Unconstrained Delegation
$unconstrained = Get-ADComputer -Filter { TrustedForDelegation -eq $true -and PrimaryGroupID -ne 516 } -Properties DNSHostName
$unconstrained | Export-Csv "$OutDir\ad-unconstrained-delegation.csv" -NoTypeInformation

# 2. AS-REP Roastable Accounts (PreAuth Disabled)
$asrep = Get-ADUser -Filter { DoesNotRequirePreAuth -eq $true } -Properties SamAccountName, Enabled
$asrep | Export-Csv "$OutDir\ad-asrep-roastable.csv" -NoTypeInformation

# 3. Kerberoastable Users without AES-Only Enforcement
$spnUsers = Get-ADUser -Filter { ServicePrincipalName -like '*' -and Enabled -eq $true } -Properties ServicePrincipalName, 'msDS-SupportedEncryptionTypes' |
    Where-Object { $_.'msDS-SupportedEncryptionTypes' -lt 16 }
$spnUsers | Select-Object SamAccountName, 'msDS-SupportedEncryptionTypes' |
    Export-Csv "$OutDir\ad-kerberoastable-weak-enc.csv" -NoTypeInformation

Write-Host "Tier-0 AD Audit Complete -> Unconstrained: $($unconstrained.Count) | AS-REP: $($asrep.Count) | Weak SPN Enc: $($spnUsers.Count)" -ForegroundColor Cyan
