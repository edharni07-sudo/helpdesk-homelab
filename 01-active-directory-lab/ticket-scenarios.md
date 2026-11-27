# Active Directory Ticket Scenarios

Work each ticket in the lab. Create the problem first (the **Set up** line), then fix it as if a user called you. Write your own notes in the **My resolution** line — what you checked, what you did, how you confirmed it worked.

---

### AD-01 · Account locked out
**User says:** "It says my account is locked. I've got a meeting in 10 minutes."
**Set up:** On CLIENT01, try to sign in as `omartin` (Olivia Martin) with the wrong password 5 times.
**Fix (GUI):** ADUC → View → Advanced Features → find Olivia Martin → Properties → Account tab → tick **Unlock account** → OK.
**Fix (PowerShell):** `Find-LockedOutUsers` then `Unlock-LabUser -Username omartin`
**Ask/confirm:** Did they recently change their password? (Old password saved on a phone or mapped drive is the usual cause of repeat lockouts.)
**My resolution:**

### AD-02 · Forgot password
**User says:** "I came back from vacation and can't remember my password."
**Set up:** None.
**Fix:** Verify identity first (employee ID / manager callback — never reset on a name alone). ADUC → right-click user → **Reset Password** → tick **User must change password at next logon** and **Unlock the user's account**.
**My resolution:**

### AD-03 · New hire starting Monday
**User says (manager):** "Grace Lee's new coordinator, Ben Clarke, starts Monday in Operations."
**Fix:** Add a row to `users.csv` and run `03-Bulk-Create-Users.ps1`, or ADUC → Operations OU → New → User. Add to `SG-Operations`. Confirm he can sign in and open `S:\Operations`.
**My resolution:**

### AD-04 · Can't open the Finance folder
**User says (Daniel Nguyen):** "I get 'access denied' on the Finance shared folder."
**Set up:** Remove `dnguyen` from `SG-Finance`.
**Fix:** Check membership: `Get-LabUserInfo dnguyen`. Confirm with his manager that he should have access, add him back, have him **sign out and back in** (group membership refreshes at sign-in).
**My resolution:**

### AD-05 · Moved departments
**User says (HR):** "Fatima Ali is moving from Sales to Finance today."
**Fix:** Move her account to the Finance OU, update Department/Title, add to `SG-Finance`, **remove** from `SG-Sales` (least privilege — don't just add).
**My resolution:**

### AD-06 · Employee leaving
**User says (HR):** "Jacob Morin's last day is today at 5 pm."
**Fix:** `Disable-LabLeaver -Username jmorin` — disable (don't delete; you may need the account's files and mailbox), remove groups, move to Disabled Users, note the date.
**My resolution:**

### AD-07 · Password expired
**User says:** "Windows says my password has expired and won't let me change it."
**Set up:** ADUC → user → Account tab → tick **User must change password at next logon**.
**Fix:** Walk them through Ctrl+Alt+Del → Change a password, explaining the 12-character complexity rule. If they're remote with no VPN, reset it for them instead.
**My resolution:**

### AD-08 · Mapped drive missing
**User says:** "My S: drive disappeared."
**Set up:** On CLIENT01, right-click S: → Disconnect.
**Fix:** Run `gpupdate /force` and sign out/in. If still missing: `gpresult /r` — is the Map S Drive GPO listed? Is the user in the right OU? Can they reach `\\DC01\Shared` directly?
**My resolution:**

### AD-09 · Computer lost trust with the domain
**User says:** "It says 'the trust relationship between this workstation and the primary domain failed'."
**Set up:** On DC01, ADUC → Computers OU → right-click CLIENT01 → **Reset Account**.
**Fix:** Sign in to CLIENT01 with a local admin account, then in PowerShell as admin:
`Test-ComputerSecureChannel -Repair -Credential LAB\Administrator` → restart.
**My resolution:**

### AD-10 · Give the helpdesk password-reset rights (without Domain Admin)
**Request (IT manager):** "Tier 1 needs to reset passwords but shouldn't be Domain Admins."
**Fix:** ADUC → right-click `_LAB\Users` OU → **Delegate Control** → add `SG-Helpdesk` → tick **Reset user passwords and force password change at next logon**. Test: sign in as `jsmith` (in SG-Helpdesk) with RSAT tools and reset another user's password.
**My resolution:**
