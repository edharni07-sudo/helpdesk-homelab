# Project 3 — Microsoft 365 Admin & PowerShell Automation

> **Status:** 🚧 In progress — update to ✅ Complete when the checklist is done.

**Goal:** Do the Microsoft 365 tasks a helpdesk handles every week (new users, licences, MFA, shared mailboxes) and script the repetitive ones.

**Tools:** Microsoft 365 admin center, Microsoft Entra admin center, Exchange admin center, Microsoft Graph PowerShell, Exchange Online PowerShell

**Time:** A weekend.

---

## 1. Get a Microsoft 365 tenant

- Sign up for a **Microsoft 365 Business Premium free trial** (one month, up to 25 users) at microsoft.com. It may ask for a payment card — **set a calendar reminder to cancel before it renews**.
- Alternative: the Microsoft 365 Developer Program sandbox, if you qualify for one.

You'll get a domain like `yourname.onmicrosoft.com`. Sign in at **admin.microsoft.com**.

📸 **Screenshot:** Admin center home page.

## 2. Do it by hand first (GUI)

Interviewers ask "how would you…?" — know the clicks before the script.

| Task | Where |
|------|-------|
| Create a user + assign a licence | admin.microsoft.com → Users → Active users → **Add a user** |
| Reset a password | Active users → select user → **Reset password** |
| Block sign-in for a leaver | Active users → select user → **Block sign-in** |
| Turn on MFA for everyone | entra.microsoft.com → Identity → Overview → Properties → **Manage security defaults** → Enabled |
| Require a user to re-register MFA (new phone) | entra.microsoft.com → Users → select user → Authentication methods → **Require re-register multifactor authentication** |
| Create a shared mailbox | admin.microsoft.com → Teams & groups → **Shared mailboxes** → Add |
| Create a Microsoft 365 group / distribution list | Teams & groups → Active teams & groups → **Add a group** |
| Check service health | admin.microsoft.com → Health → **Service health** |

📸 **Screenshots:** new user with licence; security defaults enabled; shared mailbox with members; MFA setup on your phone.

## 3. Script it (PowerShell)

On your own Windows PC, open PowerShell **as your normal user** and install the modules once:

```powershell
Install-Module Microsoft.Graph -Scope CurrentUser
Install-Module ExchangeOnlineManagement -Scope CurrentUser
```

| Script | What it does |
|--------|--------------|
| [`New-M365UsersFromCsv.ps1`](scripts/New-M365UsersFromCsv.ps1) | Bulk-creates cloud users from `m365-users.csv`, sets location, assigns a licence, forces password change |
| [`Get-M365LicenseReport.ps1`](scripts/Get-M365LicenseReport.ps1) | Lists every user with their licence and sign-in status — exports to CSV |
| [`New-SharedMailbox.ps1`](scripts/New-SharedMailbox.ps1) | Creates a shared mailbox and gives a list of users Full Access + Send As |
| [`Get-PCHealthReport.ps1`](scripts/Get-PCHealthReport.ps1) | Runs on any Windows PC: OS, uptime, disk space, RAM, IP, recent errors — the first things to check on a "my PC is slow" ticket |
| [`Clear-UserTempFiles.ps1`](scripts/Clear-UserTempFiles.ps1) | Safely clears temp files and the Teams cache for the signed-in user |

Example run:

```powershell
cd .\scripts
.\New-M365UsersFromCsv.ps1 -CsvPath .\m365-users.csv -Domain yourname.onmicrosoft.com
.\Get-M365LicenseReport.ps1
.\New-SharedMailbox.ps1 -Name "Support" -Alias support -Members "jsmith@yourname.onmicrosoft.com","ppatel@yourname.onmicrosoft.com"
.\Get-PCHealthReport.ps1
```

📸 **Screenshots:** each script's output; the CSV report opened in Excel.

## Screenshot checklist

- [ ] Admin center home
- [ ] User created + licensed (GUI)
- [ ] Security defaults on
- [ ] Shared mailbox members
- [ ] Bulk user script output
- [ ] Licence report CSV
- [ ] PC health report output

## Before the trial ends

Export your screenshots, then cancel the trial subscription in **Billing → Your products**.
