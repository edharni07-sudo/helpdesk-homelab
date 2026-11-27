# 15 Practice Tickets

Each ticket has the user's message, a suggested priority, and the troubleshooting path a Tier 1 agent would follow. Log each one in osTicket, work it, and write the final resolution in your own words.

**Priority guide:** P1 = many people or a business-critical system down · P2 = one person fully blocked · P3 = one person, workaround exists · P4 = request or question

| # | Subject | Topic | Priority |
|---|---------|-------|----------|
| 1 | Can't sign in — account locked | Account & Password | P2 |
| 2 | Printer on 2nd floor says offline | Printing | P3 |
| 3 | Outlook stuck on "Disconnected" | Email/M365 | P2 |
| 4 | No Wi-Fi on laptop, phone works | Network/Wi-Fi | P2 |
| 5 | Computer very slow since this morning | Hardware | P3 |
| 6 | Need Adobe Acrobat installed | Software | P4 |
| 7 | New hire starting Monday | New Hire / Leaver | P3 |
| 8 | Teams has no audio in meetings | Software | P3 |
| 9 | Second monitor not detected | Hardware | P3 |
| 10 | Suspicious email asking to "verify account" | Email/M365 | P2 |
| 11 | Shared drive S: missing | Network/Wi-Fi | P3 |
| 12 | Whole office can't reach the internet | Network/Wi-Fi | P1 — **Tier 2** |
| 13 | MFA prompt — got a new phone | Account & Password | P2 |
| 14 | Laptop won't turn on | Hardware | P2 |
| 15 | File server out of space errors | Hardware | P2 — **Tier 2** |

---

### 1 · Can't sign in — account locked (P2)
> "Hi, it says my account is locked out and I have a client call at 10."

1. Verify identity (employee ID or callback).
2. Check status in ADUC / `Get-LabUserInfo`. Locked: yes.
3. Unlock; ask if they recently changed their password and have it saved on a phone or another device (repeat-lockout cause).
4. Confirm they can sign in. Link KB-01.

### 2 · Printer on 2nd floor says offline (P3)
> "The HP printer by the kitchen shows Offline on my computer."

1. Ask: is it offline for everyone or just you? Any error on the printer's screen?
2. Check the printer is powered on and has an IP (print config page); ping it.
3. On the PC: Settings → Printers → open queue → clear stuck jobs; uncheck "Use printer offline".
4. Restart the Print Spooler service (`services.msc`).
5. If the IP changed, remove and re-add the printer. Note: printers should have reserved IPs — flag to Tier 2.

### 3 · Outlook stuck on "Disconnected" (P2)
> "Outlook says Disconnected at the bottom and no new emails since 9."

1. Check Outlook on the web (outlook.office.com) — if mail is there, the mailbox is fine; problem is the desktop client.
2. Check internet/VPN; check Microsoft 365 service health.
3. Close Outlook → restart. Try `outlook.exe /safe` to rule out add-ins.
4. If still failing, create a new Outlook profile (Control Panel → Mail → Show Profiles → Add).

### 4 · No Wi-Fi on laptop, phone works (P2)
> "My laptop won't connect to the office Wi-Fi but my phone is fine."

1. Airplane mode off? Wi-Fi switch/Fn key?
2. Forget the network and reconnect.
3. `ipconfig /all` — 169.254.x.x address means no DHCP lease → `ipconfig /release` then `/renew`.
4. `netsh winsock reset` and `ipconfig /flushdns`, restart.
5. Update/reinstall the Wi-Fi driver from Device Manager.

### 5 · Computer very slow since this morning (P3)
> "Everything takes forever to open today."

1. Task Manager → sort by CPU, Memory, Disk. Look for one process hogging.
2. When was the last restart? (`systeminfo | find "Boot Time"`) — restart if days ago.
3. Check free disk space; run Disk Cleanup.
4. Check for a Windows Update installing in the background.
5. Run a Microsoft Defender quick scan.

### 6 · Need Adobe Acrobat installed (P4)
> "Can I get Acrobat to edit PDFs?"

1. Check if the software is approved and if a licence is available; get manager approval if required.
2. Install from the company software portal / deploy via the approved method.
3. Confirm it opens and is licensed. Set as default PDF app if wanted.

### 7 · New hire starting Monday (P3)
> "Ben Clarke joins Operations on Monday — please set him up."

1. Create AD account in the right OU, add to department groups (see AD lab AD-03).
2. Create M365 user, assign licence, set up MFA on day one (see Project 3).
3. Prepare laptop: domain-joined, updated, standard apps.
4. Send manager the sign-in details through the approved secure method.

### 8 · Teams has no audio in meetings (P3)
> "I can see everyone in Teams but can't hear them."

1. Teams → Settings → Devices: is the right speaker selected? Make a test call.
2. Windows sound settings: output device, volume, not muted.
3. Unplug/replug headset; try a different USB port.
4. Clear the Teams cache or sign out and back in.

### 9 · Second monitor not detected (P3)
> "My second screen is black after I moved desks."

1. Check both ends of the cable and the monitor's input source.
2. Win + P → Extend. Settings → Display → Detect.
3. Try a different cable/port; dock firmware and display driver update.

### 10 · Suspicious email (P2)
> "I got an email from 'Microsoft Support' saying my mailbox will be deleted unless I log in. Is this real?"

1. Thank them for reporting — don't scold.
2. Ask: did you click the link or enter your password?
3. If yes: reset password immediately, revoke sessions, check MFA methods and inbox rules for anything new. Escalate to security.
4. If no: report it as phishing (Report button in Outlook), block sender, check if others received it.

### 11 · Shared drive S: missing (P3)
> "My S: drive is gone."

1. Can they browse to `\\DC01\Shared` directly? If yes → mapping problem; if no → network/permissions.
2. `gpupdate /force`, sign out/in.
3. `gpresult /r` — is the drive map GPO applied? Is the user in the right OU/group?

### 12 · Whole office can't reach the internet (P1 — escalate to Tier 2)
> "Nobody on the 3rd floor can get online."

1. Confirm scope: how many people, which floors? Wired and Wi-Fi?
2. Quick checks: can a PC ping the gateway? Ping 8.8.8.8? Resolve a name (`nslookup google.com`)?
3. Check provider status page.
4. **Escalate to Infrastructure** with: start time, scope, tests done and results. Update affected users every 30 minutes.

### 13 · MFA — got a new phone (P2)
> "I got a new phone and now I can't approve the sign-in prompt."

1. Verify identity strongly (this is a common social-engineering trick).
2. In Entra admin center → user → Authentication methods → **Require re-register MFA** (or delete the old Authenticator method).
3. Walk them through setting up Microsoft Authenticator on the new phone at aka.ms/mysecurityinfo. Link KB-03.

### 14 · Laptop won't turn on (P2)
> "I pressed the power button and nothing happens."

1. Is the charger light on? Try a different outlet and charger.
2. Hold the power button 30 seconds (hard reset), then try again.
3. Disconnect dock and peripherals, try again.
4. Still dead → issue a loaner laptop, send for hardware repair/warranty.

### 15 · File server out of space (P2 — escalate to Tier 2)
> "I get 'There is not enough space' when saving to the S: drive."

1. Confirm it happens for others too.
2. Check free space on the share (right-click → Properties).
3. **Escalate to Infrastructure** with the share name, free space and how many users are affected. Tell users to save locally for now and move files later.
