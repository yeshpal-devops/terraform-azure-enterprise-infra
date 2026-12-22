"""Deterministic cost allocation report from normalized local exports."""
import argparse
import csv
import json
import re
from collections import defaultdict
from datetime import date
from decimal import Decimal, InvalidOperation
from pathlib import Path

def amount(v):
    try:
        x=Decimal(str(v))
        if not x.is_finite(): raise ValueError("Cost must be finite")
        return x
    except InvalidOperation as exc:
        raise ValueError("Invalid cost") from exc

def currency(v):
    v=str(v).upper()
    if not re.fullmatch("[A-Z]{3}",v): raise ValueError("Invalid currency code")
    return v

def report(rows,budgets):
    totals=defaultdict(Decimal)
    breakdown=defaultdict(Decimal)
    for row in rows:
        period=date.fromisoformat(row["date"]).strftime("%Y-%m")
        owner=row["owner"].strip() or "UNALLOCATED"
        cloud=row["cloud"].strip().lower()
        if cloud not in {"azure","aws","gcp"}: raise ValueError("Unsupported cloud")
        key=(period,owner,currency(row["currency"]))
        cost=amount(row["cost"])
        totals[key]+=cost
        breakdown[key+(cloud,)]+=cost
    limits={}
    for b in budgets:
        key=(date.fromisoformat(b["month"]+"-01").strftime("%Y-%m"),b["owner"],currency(b["currency"]))
        if key in limits or amount(b["limit"])<0: raise ValueError("Duplicate or negative budget")
        limits[key]=amount(b["limit"])
    results=[]
    for key in sorted(set(totals)|set(limits)):
        month,owner,ccy=key
        cost=totals[key]
        limit=limits.get(key)
        results.append({"month":month,"owner":owner,"currency":ccy,"cost":str(cost),"budget":None if limit is None else str(limit),"over_budget":None if limit is None else cost>limit,"by_cloud":{c:str(breakdown[key+(c,)]) for c in ("azure","aws","gcp") if key+(c,) in breakdown}})
    return results

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("costs",type=Path); p.add_argument("budgets",type=Path); a=p.parse_args()
    with a.costs.open(newline="",encoding="utf-8") as f:
        print(json.dumps(report(csv.DictReader(f),json.loads(a.budgets.read_text())),indent=2))
if __name__=="__main__": main()
