# Enterprise Azure Secure Platform — hub/spoke foundation

This isolated Terraform lab models a dedicated hub and workload spoke, bidirectional peering, scoped inbound HTTPS, disabled implicit outbound access, and centralized Log Analytics. The earlier [private storage example](../../secure-private-storage/) complements this design; it is not automatically deployed here. No live cloud deployment is claimed.

```mermaid
flowchart LR
 H[Hub VNet / shared-services subnet] -->|VNet peering| S[Spoke VNet / workload subnet]
 S --> N[NSG: HTTPS from hub only]
 S -. future diagnostics .-> L[Log Analytics]
```

## Validate / plan

Use Terraform >= 1.7, AzureRM 4.57.x, a sandbox subscription and an approved region. The mocked test does not require cloud credentials, but provider download does.

```bash
terraform init -backend=false
terraform fmt -check -recursive
terraform validate
terraform test
terraform plan -var 'subscription_id=YOUR_SANDBOX_UUID'
```

The final plan requires approved Azure credentials and a registered provider. Do not apply in production. Log Analytics and connected services can incur charges; review the plan and cost before any sandbox deployment. State is local for this lab; bootstrap a protected remote state backend before team use.

## Design limits

No Azure Firewall, UDR egress routing, gateway transit, AKS, Azure Policy, DNS forwarding, virtual machines or diagnostic sources are deployed. Peering is not transitive; NSG rules are not a substitute for central egress controls. Next: protected state, firewall/routing, shared DNS, private endpoints, workload identities, diagnostic settings and threat-model/restore drills.
