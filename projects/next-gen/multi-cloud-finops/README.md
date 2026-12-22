# Multi-Cloud FinOps Allocation & Budget Monitor

Normalize synthetic Azure/AWS/GCP cost records into a monthly owner and currency summary. Decimal arithmetic avoids floating-point drift; currencies remain separate. Unknown ownership is assigned UNALLOCATED. The report flags budget overruns without claiming savings or converting exchange rates.

```bash
python -m unittest -v
python finops.py sample-costs.csv sample-budgets.json
```

Input: CSV with date (YYYY-MM-DD), cloud, owner, currency (3-letter ISO-style code), cost. Budgets: JSON array containing month, owner, currency and limit. Negative entries can represent credits; accounting conventions must be agreed before actual usage. No real billing, vendor credentials, accounts, or spending actions.

Next: ingestion using approved Azure Cost Management exports and equivalent cloud exports, tags/allocation policies, amortized-cost reconciliation, anomaly detection, dashboard and documented alert ownership.
