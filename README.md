# Active Directory Tier-0 Hardening — Windows LAPS, gMSA & Kerberos Armoring

Enterprise Active Directory security engineering toolkit focused on **Tier-0 compromise prevention**: native **Windows LAPS (Encrypted AD/Entra backup)**, **Group Managed Service Accounts (gMSA)** eliminating static service passwords, **Authentication Policy Silos**, **Protected Users**, **Kerberos Armoring (FAST) + AES-256**, and an automated **Tier-0 Shadow-Admin & Delegation Auditor**.

## Architecture Overview

![AD Tier-0 Hardening Architecture](docs/images/architecture.png)

## Deployment Workflow

![AD Tier-0 Deployment Flow](docs/images/deployment-flow.png)

## Repository Contents

| Path | Description |
|---|---|
| `scripts/Deploy-WindowsLapsEncrypted.ps1` | Extends AD schema for native Windows LAPS, grants computer self-permissions on target OUs, and validates encrypted password backup. |
| `scripts/Deploy-gMSAAndServiceMigration.ps1` | Initializes KDS Root Key (if absent), creates least-privilege gMSA accounts, and binds allowed host security groups. |
| `scripts/Configure-Tier0AuthPolicySilo.ps1` | Creates a Tier-0 Authentication Policy + Silo restricting Domain Admins to Privileged Access Workstations (PAWs) with 4-hour TGT lifetimes. |
| `scripts/Audit-Tier0ShadowAdminsAndDelegation.ps1` | Scans Domain Controllers, AdminSDHolder, and AD accounts for Unconstrained Delegation, Kerberoastable RC4 SPNs, AS-REP Roasting, and unexpected DCSync ACLs. |
| `runbooks/krbtgt-double-rotation-and-tier0-sop.md` | Safe double-reset KRBTGT rotation runbook (10+ hour replication gap) and Tier-0 emergency incident checklist. |

## Real-World Enterprise Context (Saudi Arabia & Egypt)

Active Directory Tier-0 hardening program for a multi-branch enterprise in KSA/Egypt eliminating credential theft paths (Kerberoasting, DCSync, Unconstrained Delegation) via native Windows LAPS, gMSA, Authentication Policy Silos, and KRBTGT double rotation.

## Prerequisites & Target Environment

| Requirement | Specification |
|---|---|
| **Forest Level** | Windows Server 2016+ Domain/Forest Functional Level with Win2022 DCs |
| **Privileges** | Schema Admin (one-time LAPS schema update) + Domain Admin on PAW |
| **PowerShell** | ActiveDirectory & LAPS PowerShell modules on hardened management station |
| **Ports** | TCP/UDP 88 (Kerberos FAST), TCP 636 (LDAPS), TCP 445 (SYSVOL GPO) |

## Quick-Start Implementation Steps

1. **Clone & Review Parameters:**
   ```bash
   git clone https://github.com/Eng-WaleedHassan/ad-tier0-hardening-laps-gmsa-kerberos.git
   cd ad-tier0-hardening-laps-gmsa-kerberos
   ```
2. **Run PowerShell Automation & Compliance Audits:**
   ```powershell
   .\scripts\Audit-Tier0ShadowAdminsAndDelegation.ps1
   .\scripts\Configure-Tier0AuthPolicySilo.ps1
   .\scripts\Deploy-WindowsLapsEncrypted.ps1
   ```

## Post-Deployment Verification Commands

```bash
Get-LapsADPassword -Identity <TestWorkstation>  # Confirm encrypted password stored
Get-ADServiceAccount -Filter * | Select Name, PrincipalsAllowedToRetrieveManagedPassword
Get-ADAuthenticationPolicySilo | Format-Table Name, UserAllowedToAuthenticateFrom
```

## Deployment Gotchas & Lessons Learned

- When rotating `krbtgt`, wait at least 10 hours between the first and second reset and confirm zero `repadmin` errors across all sites; rotating twice back-to-back invalidates active Kerberos tickets enterprise-wide.

## KSA & Egypt Multi-Site Topology & IP Plan

![ad-tier0-hardening-laps-gmsa-kerberos Topology](docs/images/topology-and-matrix.png)

## Enterprise IP Addressing & VLAN Allocation Plan (KSA & Egypt)

| Site / Segment | Subnet / CIDR | VLAN | Purpose & Security Zone |
|---|---|---|---|
| **Riyadh HQ — Core Servers & AD** | `10.10.10.0/24` | VLAN 10 | Domain Controllers, AD CS PKI, DNS/DHCP, Management |
| **Riyadh HQ — ERP & App Tier** | `10.10.20.0/24` | VLAN 20 | SQL Always On, VMware vCenter, ERP/SharePoint/RDS |
| **Riyadh HQ — Backup & Storage** | `10.10.30.0/24` | VLAN 30 | Veeam v12 Hardened Linux Immutable Repo, iSCSI/vSAN |
| **Cairo Operations / DR Site** | `10.20.10.0/24` | VLAN 10 | Cairo Local DC, Branch File Sync, Secondary Firewall |
| **Regional Branches (Jeddah/Dammam/Alex)** | `10.30.0.0/16` | VLAN 40 | Branch Users, POS/Kiosk, Branch Switching & Wi-Fi |
| **Azure UAE North Hub & Spokes** | `10.100.0.0/16` | Cloud VNet | GatewaySubnet, Azure Firewall, Private Endpoints, AVD |
| **Isolated OT / Medical IoT / Quarantine** | `10.90.0.0/24` | VLAN 90/999 | Zero-Trust Isolated Zone (No Direct Internet Egress) |


## Notion Workspace Integration

Import the bundled `notion/` folder (`notion/Notion-Project-Hub.md` + `notion/implementation-tasks.csv`) directly into **Notion** (*Settings → Import → Markdown & CSV*) for an interactive project hub and task board.

## Author, Services & Direct Contact

**Waleed Abdel Wanis Hassan Hassanin** — *Senior IT Infrastructure & Systems Engineer | Founder of ServaSpace*  
12+ years of hands-on enterprise experience across **Saudi Arabia (Riyadh — Council of Cooperative Societies, 2015–2024; Al Sabiqat Technical Consultant, 2024–Present)** and **Egypt (Cairo — Independent Senior Consultant & Founder of ServaSpace)**.

- **Personal CV & Portfolio Website:** [https://waleedhassan.servaspace.com](https://waleedhassan.servaspace.com) *(Official ATS Executive CV & PDF)*
- **Enterprise IT & Cloud Services:** [https://servaspace.com](https://servaspace.com)
- **WhatsApp (Primary):** [+20 103 7777 823](https://wa.me/201037777823)
- **WhatsApp (Secondary):** [+20 155 44 82 882](https://wa.me/201554482882)
- **LinkedIn:** [https://www.linkedin.com/in/Eng-WaleedHassan](https://www.linkedin.com/in/Eng-WaleedHassan)
- **GitHub:** [https://github.com/Eng-WaleedHassan](https://github.com/Eng-WaleedHassan)
- **Email:** [eng.waleedhassan12@gmail.com](mailto:eng.waleedhassan12@gmail.com)
- **Certifications:** Fortinet NSE 4 FortiOS (2026) | Microsoft SC-300, AZ-104, MD-102 (2026) | Cisco CCNP Enterprise | MCSE (Cloud, Productivity, SharePoint, Server) | MCSA | Veeam & VMware Enterprise Specialist
