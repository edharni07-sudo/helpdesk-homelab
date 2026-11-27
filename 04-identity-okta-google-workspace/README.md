# Project 4 — Identity & SaaS Admin (Okta + Google Workspace)

> **Status:** 🚧 In progress — update this line to ✅ Complete when every checklist item below is done.

**Why this project:** Most remote IT support postings I read for fully remote companies ask for the same things: manage users and groups in **Okta** and **Google Workspace**, handle **MFA** problems (lost phone, lockouts), and run **onboarding/offboarding** across many SaaS apps. My Active Directory and Microsoft 365 labs cover Microsoft environments. This project covers the other big stack.

**Tools:** Okta Integrator Free Plan, Google Workspace (14-day trial), Python 3 + Okta Users API

**Time:** One weekend. Do the Google Workspace part inside its 14-day trial.

---

## Part A — Okta

### 1. Get a free Okta org
1. Go to **developer.okta.com/signup** → Okta Workforce Identity → **Sign up for Integrator Free Plan**.
2. Verify your email, set your password and an authenticator.
3. Note your org URL (looks like `https://integrator-1234567.okta.com`).

> The free plan has a small user limit, so this lab uses 6 users.

📸 Screenshot: Okta Admin Console dashboard.

### 2. Users and groups
| Do this | Where |
|---------|-------|
| Create 6 users (same names as `sample-users.csv` in the scripts folder) | Directory → People → Add person |
| Create groups `Okta-IT`, `Okta-Sales`, `Okta-Finance` | Directory → Groups → Add group |
| Add each user to their department group | Group → Assign people |
| Create a **group rule**: if `department` = Sales → add to `Okta-Sales` | Directory → Groups → Rules |

📸 Screenshots: People list, a group with members, the group rule.

### 3. Apps and access
1. **Applications → Browse App Catalog** → add a **Bookmark App** (e.g. "Company Wiki") and assign it to `Okta-IT` only.
2. Sign in to the End-User Dashboard as an IT user (app visible) and a Sales user (app hidden).

📸 Screenshot: the same dashboard seen by two different users.

### 4. MFA and the tickets you'll actually get
| Scenario | What to do in Okta |
|----------|--------------------|
| New phone, can't approve sign-in | People → user → **More actions → Reset Authenticators** → user re-enrols at next sign-in |
| Forgot password | People → user → **Reset password** (sends email) or set a temporary one |
| Locked out after too many attempts | People → user → **Unlock** |
| Suspicious sign-in reported | **Reports → System Log**, filter by user → review → **Clear user sessions** + reset password |
| Leaver | People → user → **Deactivate** (removes all app access at once) |

Set an authentication policy that requires MFA for the Admin Console (**Security → Authentication Policies**).

📸 Screenshots: System Log search for one user; a reset-authenticator action.

### 5. Automate it with the Okta API (Python)
1. **Security → API → Tokens → Create token** (name it `lab-script`). Copy it once — Okta won't show it again.
2. Run:

```bash
pip install requests
export OKTA_ORG_URL="https://integrator-1234567.okta.com"
export OKTA_API_TOKEN="paste-token-here"      # never commit this to GitHub

python scripts/okta_user_report.py                 # users, status, last login, MFA factors -> CSV
python scripts/okta_offboard.py --login sales.user@example.com            # dry run: shows what would happen
python scripts/okta_offboard.py --login sales.user@example.com --confirm  # actually deactivates
```

📸 Screenshots: report CSV opened in Excel; offboard dry run vs confirm.

---

## Part B — Google Workspace (14-day trial)

1. Start a **Google Workspace Business Starter** trial at workspace.google.com. You need a domain — use one you own or buy a cheap one. **Set a reminder to cancel before day 14.**
2. In **admin.google.com**:

| Task | Where |
|------|-------|
| Org units: `/Staff/IT`, `/Staff/Sales`, `/Staff/Finance` | Directory → Organizational units |
| Bulk-add users from CSV (download the template from the console, fill it from `sample-users.csv`) | Directory → Users → **Bulk update users** |
| Groups `it@`, `sales@` with members | Directory → Groups |
| Enforce 2-Step Verification for `/Staff` | Security → Authentication → 2-step verification |
| Shared drive "Finance" — Finance group = Content manager, others none | Google Drive → Shared drives |
| Reset password / sign user out of all sessions | Directory → Users → user → Reset password / **Sign out** |
| Offboard: transfer Drive files to manager, then suspend | Users → user → **Transfer data**, then **Suspend user** |
| Audit who signed in | Reporting → Audit and investigation → **User log events** |

📸 Screenshots: OU tree, 2SV enforcement, shared-drive permissions, data-transfer screen.

---

## Screenshot checklist
- [ ] Okta dashboard, people, groups, group rule
- [ ] Same app list seen by two users
- [ ] Reset authenticators + System Log
- [ ] Python report CSV + offboard dry run
- [ ] Google OU tree + bulk user upload result
- [ ] 2SV enforced
- [ ] Shared drive permissions
- [ ] Offboarding data transfer

## Problems I hit (fill in as you go)
-

## What I'd do differently in a real company
-
