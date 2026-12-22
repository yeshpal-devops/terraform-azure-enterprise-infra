"""Read-only Azure inventory policy evaluation."""
import argparse
import json
from pathlib import Path

RULES = {
    "microsoft.storage/storageaccounts": [
        ("STG01", ("publicNetworkAccess",), "Disabled"),
        ("STG02", ("allowSharedKeyAccess",), False),
        ("STG03", ("allowBlobPublicAccess",), False)],
    "microsoft.keyvault/vaults": [
        ("KV01", ("publicNetworkAccess",), "Disabled"),
        ("KV02", ("enablePurgeProtection",), True)],
    "microsoft.containerregistry/registries": [
        ("ACR01", ("publicNetworkAccess",), "Disabled"),
        ("ACR02", ("adminUserEnabled",), False)],
    "microsoft.containerservice/managedclusters": [
        ("AKS01", ("apiServerAccessProfile", "enablePrivateCluster"), True)]
}

def evaluate(resources):
    if not isinstance(resources, list):
        raise ValueError("Expected an inventory array")
    findings = []
    seen = set()
    for resource in resources:
        if not isinstance(resource, dict) or not isinstance(resource.get("id"), str) or not isinstance(resource.get("type"), str):
            raise ValueError("Each item requires string id and type")
        if resource["id"] in seen:
            raise ValueError("Duplicate resource id")
        seen.add(resource["id"])
        for control, path, expected in RULES.get(resource["type"].lower(), []):
            actual = resource.get("properties", {})
            for key in path:
                actual = actual.get(key) if isinstance(actual, dict) else None
            status = "unknown" if actual is None or type(actual) is not type(expected) else "pass" if actual == expected else "fail"
            findings.append({"resource": resource["id"], "control": control, "field": ".".join(path), "expected": expected, "observed": actual, "status": status})
    return {"resources": len(resources), "evaluated_controls": len(findings), "summary": {s: sum(f["status"] == s for f in findings) for s in ("pass", "fail", "unknown")}, "findings": findings}

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("inventory", type=Path)
    parser.add_argument("--fail-on-findings", action="store_true")
    args = parser.parse_args()
    try:
        result = evaluate(json.loads(args.inventory.read_text()))
    except (OSError, ValueError) as exc:
        parser.error(str(exc))
    print(json.dumps(result, indent=2))
    return int(args.fail_on_findings and (result["summary"]["fail"] or result["summary"]["unknown"] or result["evaluated_controls"] == 0))

if __name__ == "__main__":
    raise SystemExit(main())
