mock_provider "azurerm" {}
run "network_baseline" {
  command = plan
  variables {
    subscription_id = "00000000-0000-0000-0000-000000000000"
  }
  assert {
    condition     = length(azurerm_virtual_network_peering.peer) == 2
    error_message = "Both peering directions required."
  }
  assert {
    condition     = alltrue([for s in azurerm_subnet.workload : s.default_outbound_access_enabled == false])
    error_message = "Disable implicit subnet outbound access."
  }
  assert {
    condition     = alltrue([for p in azurerm_virtual_network_peering.peer : !p.allow_forwarded_traffic && !p.allow_gateway_transit])
    error_message = "No forwarded traffic or gateway transit in this lab."
  }
  assert {
    condition     = length(azurerm_network_security_group.spoke.security_rule) == 2
    error_message = "Scoped ingress and explicit deny rules required."
  }
}
