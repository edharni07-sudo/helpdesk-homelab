# Project 6 — Remote Onboarding, Offboarding & Asset Tracking (Jira Service Management + Python)

> **Status:** 🚧 In progress — update to ✅ Complete when the checklist is done.

**Why this project:** Postings for remote IT support roles repeatedly ask candidates to **own onboarding and offboarding end-to-end**, **ship and track laptops** for remote staff, and work in a ticketing tool like **Jira Service Management** or ServiceNow while meeting **SLAs**. This project ties my other labs together into one repeatable process.

**Tools:** Jira Service Management (Free plan — up to 3 agents), Confluence (knowledge base), Python 3 (standard library only)

**Time:** One weekend.

---

## Part A — Jira Service Management portal

### 1. Create the site
1. Sign up for **Jira Service Management Free** at atlassian.com.
2. Create a service project from the **IT service management** template, name it `IT Help`.

### 2. Request types (Project settings → Request types)
| Request type | Fields to add | Who sees it |
|--------------|---------------|-------------|
| Get IT help | Summary, description, urgency, screenshot | Everyone |
| New hire setup | Start date, manager, department, laptop type (Windows/Mac), shipping address | Managers |
| Offboarding | Last day, manager, device return needed (Y/N) | Managers / HR |
| Access request | App name, reason, manager approval | Everyone |
| Laptop / hardware request | Item, reason | Everyone |

### 3. Queues and SLAs
- Queues: **Unassigned**, **Onboarding this week**, **Waiting for customer**, **Breaching SLA soon**.
- SLAs: *Time to first response* 4 business hours; *Time to resolution* by priority (P1 8 h, P2 24 h, P3 72 h).

### 4. Automation (Project settings → Automation)
- When a **New hire setup** request is created → create sub-tasks: *Create accounts*, *Prepare laptop*, *Ship laptop*, *Day-1 call*.
- When a request sits in **Waiting for customer** for 3 days → add a reminder comment.

> Free-plan automation runs are limited each month, so keep rules simple.

### 5. Knowledge base
Link a Confluence space and add the five KB articles from Project 2, so the portal suggests them as users type.

### 6. Work the tickets
Raise 10 requests from the portal as a "customer" and work them as the agent: at least 2 onboardings, 2 offboardings (follow the runbooks), 2 access requests, 4 general issues.

📸 Screenshots: portal home, a request form, queues, SLA timers, automation rule, a completed onboarding with sub-tasks.

---

## Part B — Runbooks
- [`runbooks/onboarding.md`](runbooks/onboarding.md) — new remote hire, from ticket to day-one call
- [`runbooks/offboarding.md`](runbooks/offboarding.md) — leaver, from HR notice to device returned

Both runbooks link the systems from my other projects (AD, Microsoft 365/Intune, Okta/Google Workspace).

---

## Part C — Asset tracking script (Python)

`scripts/asset_report.py` reads an asset inventory CSV (the kind you'd export from a spreadsheet or Jira Assets) and flags what a support team needs to act on:

- laptops whose **warranty ends in the next 90 days**
- **leavers who still have a device** assigned (cross-checked against a leavers list)
- devices **in stock** that are ready to ship to new hires
- devices **out for repair** for more than 14 days

Runs on any computer with Python 3 — no extra packages.

```bash
cd scripts
python asset_report.py --assets ../sample-data/assets.csv --leavers ../sample-data/leavers.csv
python asset_report.py --assets ../sample-data/assets.csv --leavers ../sample-data/leavers.csv --today 2026-12-01 --out report.csv
```

Run the tests:
```bash
python -m unittest test_asset_report.py
```

📸 Screenshot: report output in the terminal.

---

## Screenshot checklist
- [ ] Portal + request types
- [ ] Queues + SLA timers
- [ ] Automation rule + generated sub-tasks
- [ ] KB article suggested in portal
- [ ] Completed onboarding + offboarding tickets
- [ ] asset_report.py output

## Problems I hit (fill in as you go)
-
