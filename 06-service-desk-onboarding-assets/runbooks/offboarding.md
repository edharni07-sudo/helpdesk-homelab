# Runbook — Offboarding a Leaver

**Trigger:** "Offboarding" request from HR or the manager
**Rule:** access is removed **at the end of the last working day** — or immediately if HR says the exit is involuntary.

## Before the last day
- [ ] Confirm last day/time and time zone with HR
- [ ] Ask the manager: who gets the files and mailbox? Out-of-office message?
- [ ] Send the employee a prepaid return box/label for the laptop

## At end of last day
| System | Action | Lab reference |
|--------|--------|---------------|
| Okta | Clear sessions → **Deactivate** (removes every SSO app at once) — `okta_offboard.py` | Project 4 |
| Microsoft 365 / Entra ID | **Block sign-in**, revoke sessions, reset password | Project 3 |
| Exchange | Convert mailbox to shared or set forwarding to manager (as agreed) | Project 3 |
| Google Workspace | **Transfer data** to manager, then **Suspend** | Project 4 |
| Active Directory | `Disable-LabLeaver` (disable, remove groups, move to Disabled Users) | Project 1 |
| Intune | **Retire** personal devices; company laptop stays enrolled until returned | Project 5 |
| Shared passwords / vault | Rotate any shared passwords they knew | — |

## After
- [ ] Laptop returned → check condition, **Wipe** in Intune, mark asset `in_stock` (or `repair`)
- [ ] Run `asset_report.py` — leaver should no longer appear under "Leavers still holding devices"
- [ ] Remove licences after 30 days (licence report from Project 3) — saves money
- [ ] Close the ticket with a checklist of what was done and when
