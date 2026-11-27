# Helpdesk Home Lab — Eashan Dharni

Hands-on IT support projects built around the tickets a service desk handles every day: account lockouts, password and MFA resets, onboarding and offboarding, permissions, device management, licensing and clear documentation for end users.

I picked these projects after reading remote IT support job postings. They kept asking for Active Directory, Microsoft 365/Intune, Okta, Google Workspace, ticketing with SLAs, and onboarding/offboarding. Each folder has the steps I followed, the scripts I used, screenshots, and a **Problems I hit** section.

| # | Project | What it shows | Tools | Status |
|---|---------|---------------|-------|--------|
| 1 | [Active Directory Home Lab](01-active-directory-lab/) | Windows domain, users/groups/OUs, Group Policy, 10 account tickets | Windows Server 2022, AD DS, GPO, PowerShell | 🚧 |
| 2 | [Ticketing & Knowledge Base](02-ticketing-knowledge-base/) | Tickets from intake to closure, SLAs, escalation, KB articles | osTicket, Ubuntu Server | 🚧 |
| 3 | [Microsoft 365 Admin & PowerShell](03-m365-powershell/) | Users, licences, MFA, shared mailboxes, scripting | Microsoft 365, Entra ID, Graph PowerShell | 🚧 |
| 4 | [Identity & SaaS Admin](04-identity-okta-google-workspace/) | SSO app access, MFA resets, lifecycle, offboarding via API | Okta, Google Workspace, Python | 🚧 |
| 5 | [Device Management](05-intune-endpoint-management/) | Enrol, compliance, BitLocker, apps, remote wipe/retire | Microsoft Intune, Entra ID | 🚧 |
| 6 | [Onboarding, Offboarding & Assets](06-service-desk-onboarding-assets/) | Service portal, SLAs, automation, runbooks, asset report | Jira Service Management, Python | 🚧 |

🚧 = in progress · ✅ = complete with screenshots

## Lab layout

```
VirtualBox (host PC)
├── DC01       Windows Server 2022   192.168.50.10   Domain controller + DNS/DHCP (lab.local)
├── CLIENT01   Windows 11            domain-joined   On-prem workstation
├── TICKETS01  Ubuntu Server         192.168.50.30   osTicket
└── INTUNE01   Windows 11            NAT (internet)  Entra-joined, Intune-managed

Cloud (free plans / trials)
├── Microsoft 365 Business Premium trial  -> Entra ID, Exchange, Intune
├── Okta Integrator Free Plan
├── Google Workspace trial
└── Jira Service Management Free
```
