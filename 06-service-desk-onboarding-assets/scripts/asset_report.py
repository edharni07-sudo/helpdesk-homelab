"""
Asset report for an IT support team.

Reads an asset inventory CSV and (optionally) a leavers CSV, then reports:
  1. Warranties ending within N days (default 90)
  2. Leavers whose last day has passed but who still have devices assigned
  3. Devices in stock, ready to ship to new hires
  4. Devices in repair for longer than N days (default 14)

Standard library only - runs anywhere Python 3.9+ is installed.

Usage:
    python asset_report.py --assets assets.csv [--leavers leavers.csv]
                           [--today YYYY-MM-DD] [--warranty-days 90]
                           [--repair-days 14] [--out report.csv]
"""
import argparse
import csv
import sys
from dataclasses import dataclass
from datetime import date, timedelta

REQUIRED_COLUMNS = {"asset_tag", "type", "model", "serial", "assigned_to",
                    "status", "warranty_end", "status_since"}


@dataclass
class Finding:
    category: str
    asset_tag: str
    model: str
    assigned_to: str
    detail: str


def parse_date(value, field, tag):
    try:
        return date.fromisoformat(value.strip())
    except (ValueError, AttributeError):
        raise ValueError(f"{tag}: bad {field} '{value}' (expected YYYY-MM-DD)")


def load_assets(path):
    with open(path, newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        missing = REQUIRED_COLUMNS - set(reader.fieldnames or [])
        if missing:
            raise ValueError(f"{path} is missing columns: {', '.join(sorted(missing))}")
        return [row for row in reader if row.get("asset_tag", "").strip()]


def load_leavers(path):
    if not path:
        return {}
    with open(path, newline="", encoding="utf-8") as f:
        return {r["email"].strip().lower(): parse_date(r["last_day"], "last_day", r["email"])
                for r in csv.DictReader(f) if r.get("email", "").strip()}


def analyse(assets, leavers, today, warranty_days=90, repair_days=14):
    findings = []
    horizon = today + timedelta(days=warranty_days)

    for a in assets:
        tag = a["asset_tag"].strip()
        owner = a["assigned_to"].strip().lower()
        status = a["status"].strip().lower()
        warranty_end = parse_date(a["warranty_end"], "warranty_end", tag)
        status_since = parse_date(a["status_since"], "status_since", tag)

        if status != "retired" and today <= warranty_end <= horizon:
            days = (warranty_end - today).days
            findings.append(Finding("Warranty ending soon", tag, a["model"], owner,
                                    f"ends {warranty_end} ({days} days)"))
        elif status != "retired" and warranty_end < today:
            findings.append(Finding("Warranty expired", tag, a["model"], owner,
                                    f"ended {warranty_end}"))

        if owner and owner in leavers and leavers[owner] < today:
            findings.append(Finding("Leaver still holding device", tag, a["model"], owner,
                                    f"last day was {leavers[owner]}"))

        if status == "in_stock":
            findings.append(Finding("Ready to ship", tag, a["model"], "", "in stock"))

        if status == "repair" and (today - status_since).days > repair_days:
            findings.append(Finding("Stuck in repair", tag, a["model"], owner,
                                    f"in repair {(today - status_since).days} days"))

    return findings


def main(argv=None):
    p = argparse.ArgumentParser(description="IT asset report")
    p.add_argument("--assets", required=True)
    p.add_argument("--leavers")
    p.add_argument("--today", help="Override today's date (YYYY-MM-DD) for testing")
    p.add_argument("--warranty-days", type=int, default=90)
    p.add_argument("--repair-days", type=int, default=14)
    p.add_argument("--out", help="Write findings to this CSV file")
    args = p.parse_args(argv)

    today = date.fromisoformat(args.today) if args.today else date.today()
    try:
        assets = load_assets(args.assets)
        leavers = load_leavers(args.leavers)
        findings = analyse(assets, leavers, today, args.warranty_days, args.repair_days)
    except (OSError, ValueError) as e:
        print(f"Error: {e}", file=sys.stderr)
        return 1

    print(f"Asset report for {today} - {len(assets)} assets checked\n")
    order = ["Leaver still holding device", "Stuck in repair", "Warranty expired",
             "Warranty ending soon", "Ready to ship"]
    for category in order:
        items = [f for f in findings if f.category == category]
        print(f"{category} ({len(items)})")
        for f in items:
            who = f" - {f.assigned_to}" if f.assigned_to else ""
            print(f"  {f.asset_tag}  {f.model}{who}  [{f.detail}]")
        print()

    if args.out:
        with open(args.out, "w", newline="", encoding="utf-8") as fh:
            w = csv.writer(fh)
            w.writerow(["category", "asset_tag", "model", "assigned_to", "detail"])
            for f in findings:
                w.writerow([f.category, f.asset_tag, f.model, f.assigned_to, f.detail])
        print(f"Findings written to {args.out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
