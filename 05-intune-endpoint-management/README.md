# Project 5 — Device Management with Microsoft Intune

> **Status:** 🚧 In progress — update to ✅ Complete when the checklist is done.

**Why this project:** Remote support jobs keep asking for **MDM** experience (Intune, Jamf, Kandji): prepare a laptop for a new hire, push security settings, deploy apps, and **wipe a lost or leaver's device**. Remote teams can't hand someone a laptop in person, so this is how it's done.

**Tools:** Microsoft Intune (included in the Microsoft 365 Business Premium trial from Project 3), Microsoft Entra ID, Windows 11 Enterprise VM (VirtualBox), Microsoft Graph PowerShell

**Time:** A weekend. Do it during the same M365 trial as Project 3.

---

## 1. Prepare a fresh Windows 11 VM
1. New VirtualBox VM: Windows 11 Enterprise evaluation, 4 GB RAM, 64 GB disk, **NAT** network (it needs internet, not LabNet).
2. In VM settings → System → enable **TPM 2.0** and **Secure Boot** (needed for BitLocker and compliance).
3. At setup, create a local account.

## 2. Turn on automatic enrolment
1. **intune.microsoft.com → Devices → Enrollment → Windows → Automatic Enrollment**.
2. Set **MDM user scope = All** (or a group `Intune-Pilot` containing your test users).

## 3. Join the VM to Entra ID (this enrols it in Intune)
On the VM: **Settings → Accounts → Access work or school → Connect → Join this device to Microsoft Entra ID** → sign in as a test user from Project 3 → restart → sign in with the work account.

Check: **Intune → Devices → All devices** shows the VM within a few minutes.

📸 Screenshot: device listed in Intune with the user assigned.

## 4. Policies (create each one, assign to a group with your test user)

| Policy | Where in Intune | Settings |
|--------|-----------------|----------|
| Compliance policy "Windows Baseline" | Devices → Compliance → Create → Windows 10 and later | Require BitLocker, Secure Boot, firewall, antivirus; min OS version; mark non-compliant after 1 day |
| BitLocker | Endpoint security → Disk encryption → BitLocker | Silently enable, store recovery key in Entra ID |
| Windows Update ring "Pilot" | Devices → Windows updates → Update rings | Quality updates 0-day deferral, feature 30-day |
| Configuration profile "Lock screen" | Devices → Configuration → Settings catalog | Screen lock after 10 minutes of inactivity |
| Windows LAPS | Endpoint security → Account protection → Local admin password solution | Back up local admin password to Entra ID |

On the VM run **Settings → Accounts → Access work or school → Info → Sync**, then check **Devices → [device] → Device compliance**.

📸 Screenshots: compliance status, BitLocker recovery key in Entra (blur the key), update ring.

## 5. Deploy apps
| App | Where |
|-----|-------|
| Microsoft 365 Apps (Office) | Apps → Windows → Add → Microsoft 365 Apps |
| A Store app (e.g. Company Portal) | Apps → Windows → Add → Microsoft Store app (new) |

Assign as **Required** to your test group, sync the VM, confirm installed.

📸 Screenshot: app install status = Installed.

## 6. Remote actions — the helpdesk part
Do each from **Devices → All devices → [your VM]**:

| Ticket | Action |
|--------|--------|
| "My laptop isn't getting the new settings" | **Sync** |
| "I forgot my BitLocker PIN / it's asking for a recovery key" | Monitor → **Recovery keys** (verify identity first!) |
| "Laptop stolen" | **Wipe** (factory reset) — do this LAST, on a snapshot |
| "Employee left, personal device" | **Retire** (removes company data only) |
| "Need local admin password" | **Local admin password** (LAPS) |

Take a VirtualBox **snapshot** before the wipe so you can roll back.

📸 Screenshots: each remote action confirmation; device after wipe.

## 7. Report with PowerShell

```powershell
Install-Module Microsoft.Graph -Scope CurrentUser   # once
.\scripts\Get-IntuneDeviceReport.ps1                # compliance + last sync for every device -> CSV
```

📸 Screenshot: report output, non-compliant device flagged.

---

## Screenshot checklist
- [ ] Device enrolled in Intune
- [ ] Compliance policy + device compliant
- [ ] BitLocker key escrowed (blurred)
- [ ] Update ring
- [ ] App deployed = Installed
- [ ] Sync / LAPS / Retire / Wipe
- [ ] PowerShell report

## Problems I hit (fill in as you go)
-

## What I'd do differently in a real company
-
