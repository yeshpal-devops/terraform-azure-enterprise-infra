import csv,json,unittest
from pathlib import Path
from finops import report
class FinOpsTest(unittest.TestCase):
    def test_fixture(self):
        with open("sample-costs.csv") as f: r=report(csv.DictReader(f),json.loads(Path("sample-budgets.json").read_text()))
        usd=next(x for x in r if x["owner"]=="platform" and x["currency"]=="USD")
        self.assertEqual(usd["cost"],"20.30");self.assertTrue(usd["over_budget"])
        self.assertEqual(len(r),3)
    def test_nonfinite(self):
        with self.assertRaises(ValueError): report([{"date":"2026-12-01","cloud":"azure","owner":"x","currency":"USD","cost":"NaN"}],[])
    def test_budget_only(self):
        r=report([], [{"month":"2026-12","owner":"new","currency":"USD","limit":"5"}])
        self.assertEqual(r[0]["cost"],"0")
if __name__=="__main__": unittest.main()
