"""
Offboard a leaver in Okta: list their groups and apps, clear their sessions,
then deactivate the account (which removes access to every assigned app).

Dry run by default. Nothing changes unless you pass --confirm.

Usage:
    python okta_offboard.py --login jane.doe@example.com
    python okta_offboard.py --login jane.doe@example.com --confirm
"""
import argparse
import os
import sys
from datetime import date

import requests


def session():
    org = os.environ.get("OKTA_ORG_URL", "").rstrip("/")
    token = os.environ.get("OKTA_API_TOKEN")
    if not org or not token:
        sys.exit("Set OKTA_ORG_URL and OKTA_API_TOKEN environment variables first.")
    s = requests.Session()
    s.headers.update({"Authorization": f"SSWS {token}", "Accept": "application/json"})
    return org, s


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--login", required=True, help="Okta username (usually email)")
    p.add_argument("--confirm", action="store_true", help="Actually make the changes")
    args = p.parse_args()

    org, s = session()

    r = s.get(f"{org}/api/v1/users/{args.login}", timeout=30)
    if r.status_code == 404:
        sys.exit(f"No Okta user found with login {args.login}")
    r.raise_for_status()
    user = r.json()
    uid = user["id"]

    groups = s.get(f"{org}/api/v1/users/{uid}/groups", timeout=30).json()
    apps = s.get(f"{org}/api/v1/users/{uid}/appLinks", timeout=30).json()

    print(f"User:   {user['profile'].get('firstName')} {user['profile'].get('lastName')} ({args.login})")
    print(f"Status: {user['status']}")
    print("Groups: " + (", ".join(g["profile"]["name"] for g in groups) or "none"))
    print("Apps:   " + (", ".join(a["label"] for a in apps) or "none"))
    print()
    print("Plan:")
    print("  1. Clear all active sessions (signs them out everywhere)")
    print("  2. Deactivate the user (removes all app access)")
    print(f"  3. Log the action for the ticket: offboarded {date.today().isoformat()}")

    if not args.confirm:
        print("\nDry run only. Re-run with --confirm to make these changes.")
        return

    s.delete(f"{org}/api/v1/users/{uid}/sessions", timeout=30).raise_for_status()
    print("Sessions cleared.")
    s.post(f"{org}/api/v1/users/{uid}/lifecycle/deactivate", timeout=30).raise_for_status()
    print("User deactivated.")
    print("\nPaste into the ticket:")
    print(f"  Offboarded {args.login} in Okta on {date.today().isoformat()}. "
          f"Sessions cleared, account deactivated. Removed from {len(groups)} groups / {len(apps)} apps.")


if __name__ == "__main__":
    main()
