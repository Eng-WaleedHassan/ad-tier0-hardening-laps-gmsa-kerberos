<#
.SYNOPSIS
    Creates an enterprise Group Managed Service Account (gMSA) with 240-character auto-rotating password.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$AccountName,
    [Parameter(Mandatory)] [string]$DnsHostName,
    [Parameter(Mandatory)] [string]$AllowedHostsGroup
)

$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

if (-not (Get-KdsRootKey)) {
    Write-Host "Creating KDS Root Key (effective immediately for lab/prod readiness)..." -ForegroundColor Yellow
    Add-KdsRootKey -EffectiveTime ((Get-Date).AddHours(-10)) | Out-Null
}

New-ADServiceAccount -Name $AccountName `
    -DNSHostName $DnsHostName `
    -PrincipalsAllowedToRetrieveManagedPassword $AllowedHostsGroup `
    -KerberosEncryptionType AES128,AES256

Write-Host "gMSA '$AccountName' created with AES128/AES256 Kerberos encryption. Run 'Install-ADServiceAccount $AccountName' on target hosts." -ForegroundColor Green
