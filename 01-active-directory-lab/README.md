# Project 1 — Active Directory Home Lab

> **Status:** 🚧 In progress — update to ✅ Complete when the checklist is done.

**Goal:** Build a small Windows domain and use it to resolve the account and access tickets a helpdesk handles every day.

**Tools:** VirtualBox, Windows Server 2022 (evaluation), Windows 11 Enterprise (evaluation), Active Directory Domain Services, Group Policy, PowerShell

**Time:** About one weekend.

---

## 1. Download what you need (all free)

| Item | Where |
|------|-------|
| VirtualBox | virtualbox.org |
| Windows Server 2022 evaluation ISO (180-day) | Microsoft Evaluation Center — search "Windows Server 2022 evaluation" |
| Windows 11 Enterprise evaluation ISO (90-day) | Microsoft Evaluation Center — search "Windows 11 Enterprise evaluation" |

## 2. Create the lab network

1. VirtualBox → **File → Tools → Network Manager → NAT Networks → Create**.
2. Name it `LabNet`, IPv4 prefix `192.168.50.0/24`, **untick DHCP** (the domain controller will handle addresses).

## 3. Build the domain controller (DC01)

1. New VM: Windows Server 2022, 4 GB RAM, 2 CPUs, 50 GB disk, network adapter = **NAT Network → LabNet**.
2. Install **Windows Server 2022 Standard (Desktop Experience)**. Set the Administrator password.
3. Install VirtualBox Guest Additions (Devices menu) and reboot.
4. Copy the `scripts` folder into `C:\Lab\scripts` on DC01.
5. Open **PowerShell as Administrator** and run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
cd C:\Lab\scripts
.\01-Install-ADDS.ps1        # sets static IP, renames to DC01, reboots
# after the reboot, run it again — it promotes the server to a domain controller and reboots again
.\01-Install-ADDS.ps1
```

6. Log in as `LAB\Administrator`. Open **Server Manager → Tools → Active Directory Users and Computers** — you now have a domain called `lab.local`.

📸 **Screenshot:** Server Manager dashboard showing AD DS and DNS roles.

## 4. Add DHCP (optional but realistic)

```powershell
Install-WindowsFeature DHCP -IncludeManagementTools
Add-DhcpServerInDC -DnsName DC01.lab.local -IPAddress 192.168.50.10
Add-DhcpServerv4Scope -Name "LabNet" -StartRange 192.168.50.100 -EndRange 192.168.50.200 -SubnetMask 255.255.255.0
Set-DhcpServerv4OptionValue -ScopeId 192.168.50.0 -DnsServer 192.168.50.10 -Router 192.168.50.1
```

## 5. Create the company structure

```powershell
.\02-Create-OUs-Groups.ps1   # OUs for departments, security groups, shared folders
.\03-Bulk-Create-Users.ps1   # creates the 20 users in users.csv
```

📸 **Screenshot:** ADUC showing the `_LAB` OU tree with users inside each department.

## 6. Join a workstation (CLIENT01)

1. New VM: Windows 11, 4 GB RAM, 64 GB disk, network = **LabNet**. (In VirtualBox 7, tick "Skip unattended installation" so you can choose the edition.)
2. During setup choose **"Set up for work or school" → Sign-in options → Domain join instead** to create a local account.
3. Set DNS to the DC: **Settings → Network → Ethernet → DNS server assignment → Manual → 192.168.50.10**.
4. **Settings → System → About → Domain or workgroup → Change** → Domain `lab.local` → enter `LAB\Administrator` credentials → restart.
5. Sign in as a lab user, e.g. `LAB\jsmith` with the starter password from the script output.

📸 **Screenshot:** System properties showing `CLIENT01` is a member of `lab.local`.

## 7. Group Policy

Open **Group Policy Management** on DC01 and create these GPOs (right-click the OU → *Create a GPO in this domain, and link it here*):

| GPO | Linked to | Setting path | Value |
|-----|-----------|--------------|-------|
| Default Domain Policy (edit) | lab.local | Computer Config → Policies → Windows Settings → Security Settings → Account Policies → Password Policy | Min length 12, complexity enabled, max age 90 days |
| Default Domain Policy (edit) | lab.local | … → Account Lockout Policy | Lock after 5 bad attempts, 15-minute lockout |
| Map S Drive | _LAB\Users | User Config → Preferences → Windows Settings → Drive Maps | `\\DC01\Shared` as `S:` |
| Desktop Lockdown | _LAB\Users | User Config → Policies → Admin Templates → Control Panel | Prohibit access to Control Panel and PC settings |
| Lock Screen Timeout | _LAB\Computers | Computer Config → Policies → Windows Settings → Security Settings → Local Policies → Security Options | Interactive logon: Machine inactivity limit = 600 seconds |

On CLIENT01 run `gpupdate /force`, then `gpresult /r` to prove the policies applied.

📸 **Screenshots:** GPMC tree with linked GPOs; `gpresult /r` output; S: drive in File Explorer.

> Move CLIENT01 into the `_LAB\Computers` OU first: in ADUC, find it under **Computers**, right-click → **Move**.

## 8. Work the tickets

Open [ticket-scenarios.md](ticket-scenarios.md) and resolve all 10 scenarios. Use `04-Helpdesk-Tasks.ps1` for the PowerShell versions, but do each one **in the GUI first** — interviewers ask "walk me through unlocking an account" and expect the ADUC steps.

## Screenshot checklist (put these in `/screenshots`)

- [ ] Server Manager with AD DS + DNS
- [ ] ADUC OU tree with users
- [ ] Bulk user script output
- [ ] CLIENT01 joined to domain
- [ ] GPMC with linked GPOs
- [ ] `gpresult /r` on client
- [ ] Locked-out account → unlocked (before/after)
- [ ] Password reset with "User must change password at next logon"
- [ ] Shared folder access denied → granted after group change

## What I learned (fill this in yourself — interviewers love this)

- Hardest problem I hit and how I fixed it:
- One thing I'd do differently in a real company:
