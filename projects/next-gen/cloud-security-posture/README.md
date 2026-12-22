# Automated Azure Cloud Security Posture Management

Offline policy evaluation of a sanitized Azure Resource Graph-style JSON inventory. The program reports pass, fail and unknown separately. Missing evidence is not treated as safe.

```bash
python -m unittest -v
python audit.py sample-inventory.json
python audit.py sample-inventory.json --fail-on-findings
```

The synthetic sample intentionally has failures and unknown values. Supported checks: storage public network, shared key and blob access; Key Vault network and purge protection; ACR public network and admin account; AKS private-cluster setting. These are selected configuration checks, not a complete Azure security assessment. A failed control requires context and owner review; public access can be intentional. The CLI reads local files only, does not query Azure, alter resources, or process secrets. Export only minimal resource metadata from an authorized sandbox; never publish actual tenant inventory.

Next: read-only managed-identity collector, policy exemptions, change detection, owner workflow, diagnostic coverage and Defender integration.
