import unittest
from datetime import date

from asset_report import analyse


def asset(tag, owner="", status="assigned", warranty_end="2030-01-01", status_since="2025-01-01"):
    return {"asset_tag": tag, "type": "Laptop", "model": "Test", "serial": "X",
            "assigned_to": owner, "status": status,
            "warranty_end": warranty_end, "status_since": status_since}


class AssetReportTests(unittest.TestCase):
    today = date(2026, 12, 1)

    def categories(self, findings, tag):
        return {f.category for f in findings if f.asset_tag == tag}

    def test_warranty_ending_soon(self):
        f = analyse([asset("A1", warranty_end="2027-01-15")], {}, self.today)
        self.assertIn("Warranty ending soon", self.categories(f, "A1"))

    def test_warranty_far_away_not_flagged(self):
        f = analyse([asset("A1", warranty_end="2028-01-01")], {}, self.today)
        self.assertEqual(set(), self.categories(f, "A1"))

    def test_warranty_expired(self):
        f = analyse([asset("A1", warranty_end="2026-06-01")], {}, self.today)
        self.assertIn("Warranty expired", self.categories(f, "A1"))

    def test_leaver_with_device(self):
        f = analyse([asset("A1", owner="jo@x.com")], {"jo@x.com": date(2026, 11, 14)}, self.today)
        self.assertIn("Leaver still holding device", self.categories(f, "A1"))

    def test_leaver_not_yet_gone(self):
        f = analyse([asset("A1", owner="jo@x.com")], {"jo@x.com": date(2026, 12, 20)}, self.today)
        self.assertNotIn("Leaver still holding device", self.categories(f, "A1"))

    def test_owner_match_is_case_insensitive(self):
        f = analyse([asset("A1", owner="Jo@X.com")], {"jo@x.com": date(2026, 11, 1)}, self.today)
        self.assertIn("Leaver still holding device", self.categories(f, "A1"))

    def test_in_stock(self):
        f = analyse([asset("A1", status="in_stock")], {}, self.today)
        self.assertIn("Ready to ship", self.categories(f, "A1"))

    def test_stuck_in_repair(self):
        f = analyse([asset("A1", status="repair", status_since="2026-11-01")], {}, self.today)
        self.assertIn("Stuck in repair", self.categories(f, "A1"))

    def test_recent_repair_not_flagged(self):
        f = analyse([asset("A1", status="repair", status_since="2026-11-25")], {}, self.today)
        self.assertNotIn("Stuck in repair", self.categories(f, "A1"))

    def test_bad_date_raises(self):
        with self.assertRaises(ValueError):
            analyse([asset("A1", warranty_end="next year")], {}, self.today)


if __name__ == "__main__":
    unittest.main()
