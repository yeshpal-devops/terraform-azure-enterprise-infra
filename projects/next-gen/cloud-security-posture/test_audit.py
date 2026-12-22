import unittest
import json
from pathlib import Path
from audit import evaluate
class AuditTest(unittest.TestCase):
    def test_fixture(self):
        r=evaluate(json.loads(Path("sample-inventory.json").read_text()))
        self.assertEqual(r["summary"],{"pass":4,"fail":1,"unknown":1})
    def test_missing(self):
        r=evaluate([{"id":"x","type":"Microsoft.ContainerService/managedClusters"}])
        self.assertEqual(r["summary"]["unknown"],1)
    def test_duplicates(self):
        a={"id":"x","type":"Microsoft.KeyVault/vaults"}
        with self.assertRaises(ValueError): evaluate([a,a])
    def test_malformed(self):
        with self.assertRaises(ValueError): evaluate([{}])
if __name__=="__main__": unittest.main()
