# Runbook — Onboarding a New Remote Employee

**Trigger:** "New hire setup" request in Jira Service Management
**Target:** laptop delivered and accounts working **2 business days before** the start date

## T-10 days — ticket received
- [ ] Confirm start date, manager, department, job title, laptop type, shipping address
- [ ] Confirm which apps/groups they need (copy from a teammate in the same role — ask the manager which one)
- [ ] Reserve a laptop in the asset list (status `in_stock` → `assigned`, record asset tag)

## T-7 days — accounts
| System | Action | Lab reference |
|--------|--------|---------------|
| Active Directory (on-prem) | Create user in department OU, add to `SG-<Dept>` | Project 1 |
| Microsoft 365 / Entra ID | Create user, set usage location, assign licence, add to groups | Project 3 |
| Okta | Create user, department attribute (group rule assigns apps) | Project 4 |
| Google Workspace | Create user in correct OU, add to department group | Project 4 |
| Shared mailboxes / drives | Grant access the manager approved | Projects 3, 4 |

- [ ] Temporary password goes to the **manager**, never the personal email, and must be changed at first sign-in

## T-5 days — laptop
- [ ] Windows: confirm Autopilot/Intune profile assigned, or enrol and let policies + apps install
- [ ] Check compliance = compliant, BitLocker on, updates installed
- [ ] Label with asset tag; photo of serial number into the ticket
- [ ] Ship with tracking; add tracking number to the ticket

## T-1 day
- [ ] Confirm delivery
- [ ] Book a 30-minute day-one call

## Day 1 — call with the new hire
- [ ] Sign in, change password
- [ ] Set up MFA (KB-03)
- [ ] Open Outlook/Gmail, Teams/Slack, shared drive — confirm each works
- [ ] Show them the IT portal and how to raise a ticket
- [ ] Close the ticket with a summary of what was set up
