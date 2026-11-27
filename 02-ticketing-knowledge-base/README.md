# Project 2 — Helpdesk Ticketing & Knowledge Base

> **Status:** 🚧 In progress — update to ✅ Complete when the checklist is done.

**Goal:** Run a real ticketing system, work tickets from intake to closure the way a service desk does, and write how-to articles that non-technical users can follow on their own.

**Tools:** osTicket (free, open-source), Ubuntu Server 24.04, Apache, MariaDB, PHP

**Time:** One afternoon to set up, then a few evenings to work the tickets and write the articles.

---

## 1. Build the server (TICKETS01)

1. VirtualBox → new VM: Ubuntu Server 24.04 LTS, 2 GB RAM, 20 GB disk, network = **LabNet** (same NAT network as the AD lab). Tick **Install OpenSSH server** during setup.
2. Give it a static IP of `192.168.50.30` during install (or edit `/etc/netplan/` afterwards), DNS `192.168.50.10`.

## 2. Install osTicket

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y apache2 mariadb-server unzip \
  php php-mysql php-imap php-intl php-apcu php-xml php-mbstring php-gd php-curl libapache2-mod-php

# Database
sudo mysql_secure_installation          # set a root password, answer Y to the rest
sudo mysql -u root -p <<'SQL'
CREATE DATABASE osticket;
CREATE USER 'osticket'@'localhost' IDENTIFIED BY 'ChangeThisPassword!';
GRANT ALL PRIVILEGES ON osticket.* TO 'osticket'@'localhost';
FLUSH PRIVILEGES;
SQL
```

Download the latest release zip from the **osTicket GitHub releases page** (github.com/osTicket/osTicket/releases), copy it to the server, then:

```bash
mkdir ~/ost && unzip osTicket-v*.zip -d ~/ost
sudo mkdir -p /var/www/html/osticket
sudo cp -r ~/ost/upload/* /var/www/html/osticket/
cd /var/www/html/osticket
sudo cp include/ost-sampleconfig.php include/ost-config.php
sudo chmod 0666 include/ost-config.php
sudo chown -R www-data:www-data /var/www/html/osticket
sudo systemctl restart apache2
```

3. From CLIENT01 (or your host), open `http://192.168.50.30/osticket/setup/` and fill in the installer with the database details above.
4. Lock it down after install:

```bash
sudo rm -rf /var/www/html/osticket/setup
sudo chmod 0644 /var/www/html/osticket/include/ost-config.php
```

📸 **Screenshot:** osTicket staff dashboard after first login.

## 3. Configure it like a real service desk

In the staff panel (**Admin Panel**):

| Area | Set up |
|------|--------|
| Departments | Service Desk (Tier 1), Infrastructure (Tier 2) |
| Help Topics | Account & Password, Hardware, Software, Network/Wi-Fi, Printing, Email/M365, New Hire / Leaver |
| SLA Plans | P1 Critical 4 h · P2 High 8 h · P3 Normal 24 h · P4 Low 72 h |
| Agents | You (Tier 1) + one fake Tier 2 agent to escalate to |
| Canned responses | "Password reset complete", "Need more information", "Escalated to Tier 2", "Resolved — please confirm" |

📸 **Screenshots:** Help Topics list, SLA plans, a canned response.

## 4. Work the 15 tickets

Open [tickets.md](tickets.md). For each one:

1. Create it from the **client portal** as the user (so you see the user's side too).
2. As the agent: set help topic, priority and SLA; assign it to yourself.
3. Add **internal notes** as you troubleshoot (what you checked, what you ruled out).
4. Reply to the user in plain language.
5. Escalate the two tickets marked **Tier 2** to the Infrastructure department with a clean handoff note.
6. Close it with a resolution note.

📸 **Screenshots:** ticket queue with mixed priorities; one full ticket thread showing internal notes, user replies and the resolution; an escalation handoff note.

## 5. Knowledge base

The five articles in [`kb/`](kb/) are written for end users. Add them to osTicket under **Knowledge Base → FAQs** (category "Self-help") and link the right article in your ticket replies — that's how real service desks cut repeat tickets.

## Screenshot checklist

- [ ] osTicket dashboard
- [ ] Help topics + SLA plans
- [ ] Ticket queue (15 tickets, mixed priorities)
- [ ] One full ticket thread start to finish
- [ ] Tier 2 escalation note
- [ ] Knowledge base category with 5 articles
