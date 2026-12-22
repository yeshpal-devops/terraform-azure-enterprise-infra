# Azure Private Storage Foundation

A small, deployable reference architecture for a private Azure Blob workload. Designed as an isolated lab, not a claim of a live production deployment.

## Architecture

```mermaid
flowchart LR
  W[Authorized workload in VNet] --> D[Private DNS zone]
  W --> E[Blob private endpoint]
  E --> S[Storage account / public access disabled]
  S --> L[Log Analytics: Blob audit logs]
  I[Microsoft Entra ID / data-plane RBAC] --> W
```

The Terraform configuration creates a dedicated resource group, VNet, workload and endpoint subnets, a storage account with HTTPS/TLS 1.2, shared-key and public network access disabled, a blob private endpoint, Private DNS zone/link, soft-delete retention and Blob diagnostic settings. No workload VM, credentials, container or data is created. A suitable workload identity and network path must be supplied by the operator; private connectivity alone is not authorization.

## Validate (no subscription / no deployment)

Requires Terraform 1.7+ and access to the Terraform provider registry.

```bash
cd projects/secure-private-storage
terraform init -backend=false
terraform fmt -check -recursive
terraform validate
terraform test
```

The test uses a mocked AzureRM provider and asserts the important configuration. It does **not** establish Azure-side enforcement, connectivity, or successful deployment.

## Plan safely

Use a dedicated sandbox subscription, supported Azure region and a globally unique lower-case storage name. The subscription must already have the required resource providers registered. Authenticate using your approved Azure CLI or federated service identity and least-privilege management access. Do not put credentials in tfvars. This standalone lab intentionally has no remote backend; use a separately protected state store for collaborative deployments.

```bash
terraform init
terraform plan -var 'subscription_id=YOUR_SANDBOX_SUBSCRIPTION_ID' -var 'storage_name=YOUR_UNIQUE_STORAGE_NAME'
```

Inspect the plan, budget and controls before applying. Never apply into an employer or production subscription for this demonstration. Charges may include Private Endpoint, Private DNS, storage and Log Analytics ingestion. Remove sandbox resources after testing. No apply or destroy is automated.

## Acceptance criteria

1. Plan shows no public storage network access, HTTPS only, minimum TLS 1.2, shared keys disabled.
2. From an authorized test workload in the VNet, the blob endpoint resolves to a private address. Confirm connectivity with a suitable Entra data-plane role.
3. From an untrusted external network, data-plane access is denied. Test with your own sandbox only.
4. Blob read/write/delete diagnostic events arrive in Log Analytics after an authorized test.
5. Retention, backup/recovery, cost and policy are evaluated against the customer requirements.

## Design trade-offs and next stages

- Start with LRS in a lab; establish redundancy and recovery targets before production.
- This is a Blob-only endpoint, not a private network design for every storage service.
- Extend with a remote state bootstrap, managed workload identity, approved RBAC, Azure Policy, monitoring alerts, test workload, and restore rehearsal.
- See [AzureRM storage account](https://registry.terraform.io/providers/hashicorp/azurerm/4.57.0/docs/resources/storage_account) and [private endpoint](https://registry.terraform.io/providers/hashicorp/azurerm/4.57.0/docs/resources/private_endpoint).

Status: infrastructure source and mock tests authored; Azure deployment has not been performed.
