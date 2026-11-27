"""
Okta user report: every user with status, last login and enrolled MFA factors.

Useful for: finding accounts with no MFA, spotting stale accounts nobody has
used in months, and answering "who has access?" questions quickly.

Usage:
    export OKTA_ORG_URL="https://integrator-1234567.okta.com"
    export OKTA_API_TOKEN="..."
    python okta_user_report.py [--out okta_users.csv] [--stale-days 60]
"""
import argparse
import csv
import os
import sys
from datetime import datetime, timezone

import requests


def get_session():
    org = os.environ.get("OKTA_ORG_URL", "").rstrip("/")
    token = os.environ.get("OKTA_API_TOKEN")
    if not org or not token:
        sys.exit("Set OKTA_ORG_URL and OKTA_API_TOKEN environment variables first.")
    s = requests.Session()
    s.headers.update({
        "Authorization": f"SSWS {token}",
        "Accept": "application/json",
    })
    return org, s


def get_all(session, url):
    """Follow Okta's Link: rel="next" pagination."""
    while url:
        r = session.get(url, timeout=30)
        r.raise_for_status()
        yield from r.json()
        url = r.links.get("next", {}).get("url")


def days_since(iso):
    if not iso:
        return None
    then = datetime.fromisoformat(iso.replace("Z", "+00:00"))
    return (datetime.now(timezone.utc) - then).days


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--out", default="okta_users.csv")
    p.add_argument("--stale-days", type=int, default=60)
    args = p.parse_args()

    org, s = get_session()
    rows = []
    for u in get_all(s, f"{org}/api/v1/users?limit=200"):
        factors = list(get_all(s, f"{org}/api/v1/users/{u['id']}/factors"))
        factor_types = sorted({f.get("factorType", "?") for f in factors if f.get("status") == "ACTIVE"})
        prof = u.get("profile", {})
        idle = days_since(u.get("lastLogin"))
        rows.append({
            "login": prof.get("login"),
            "name": f"{prof.get('firstName', '')} {prof.get('lastName', '')}".strip(),
            "department": prof.get("department", ""),
            "status": u.get("status"),
            "last_login": u.get("lastLogin") or "never",
            "days_since_login": "" if idle is None else idle,
            "mfa_factors": ", ".join(factor_types) or "NONE",
        })

    with open(args.out, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()) if rows else ["login"])
        w.writeheader()
        w.writerows(rows)

    active = [r for r in rows if r["status"] == "ACTIVE"]
    no_mfa = [r for r in active if r["mfa_factors"] == "NONE"]
    stale = [r for r in active if r["days_since_login"] != "" and r["days_since_login"] >= args.stale_days]

    print(f"{len(rows)} users written to {args.out}")
    print(f"Active users with no MFA enrolled: {len(no_mfa)}")
    for r in no_mfa:
        print(f"  - {r['login']}")
    print(f"Active users idle {args.stale_days}+ days: {len(stale)}")
    for r in stale:
        print(f"  - {r['login']} ({r['days_since_login']} days)")


if __name__ == "__main__":
    main()
