# Azure Enterprise IaC — engineering design

![Reference architecture](engineering-architecture.svg)

## Design and scope

Dev includes reusable Azure modules for networking, VM administration, Kubernetes, data services and a monitoring workspace.

## Security boundaries

The Prod root is not complete. The architecture is a configuration reference, not a statement of live resource state.

State and historical secrets require review; before planning replace real identifiers and rotate any previously exposed credentials.

## Verification and failure behavior

Validate in a clean workspace; review all resource changes and provider findings before deploying.

Review the README and CI results for reproducible commands. Do not present a passing static or mock test as evidence of production deployment or live control effectiveness.

## Production evolution

Add diagnostic routing, private endpoints, policy, workload identity, backup/recovery, and fully validate the Prod root.
