#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
(cd cloud-security-posture && python3 -m unittest -v)
(cd multi-cloud-finops && python3 -m unittest -v)
echo "Terraform mock tests require Terraform CLI; see secure-azure-platform/README.md"
