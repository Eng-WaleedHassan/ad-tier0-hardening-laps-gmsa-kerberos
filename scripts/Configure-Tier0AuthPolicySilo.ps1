<#
.SYNOPSIS
    Creates a Tier-0 Authentication Policy & Silo restricting Domain Admins to dedicated PAWs.
#>
[CmdletBinding()]
param(
    [string]$PolicyName = 'AuthPol-Tier0-Admins',
    [string]$SiloName = 'AuthSilo-Tier0-Core',
    [int]$TgtLifetimeMinutes = 240
)

$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

New-ADAuthenticationPolicy -Name $PolicyName `
    -UserTGTLifetimeMins $TgtLifetimeMinutes `
    -UserAllowedToAuthenticateFrom "O:SYG:SYD:(XA;OICI;CR;;;WD;(@USER.ad://ext/AuthenticationSilo == `"$SiloName`"))" `
    -Enforce

New-ADAuthenticationPolicySilo -Name $SiloName `
    -UserAuthenticationPolicy $PolicyName `
    -ComputerAuthenticationPolicy $PolicyName `
    -Enforce

Write-Host "Tier-0 Authentication Policy '$PolicyName' and Silo '$SiloName' enforced ($TgtLifetimeMinutes min TGT)." -ForegroundColor Green
