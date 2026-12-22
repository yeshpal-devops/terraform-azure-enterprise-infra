terraform {
  required_version = ">= 1.7.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.57.0"
    }
  }
}
variable "subscription_id" {
  type        = string
  description = "Dedicated sandbox subscription UUID."
}
variable "location" {
  type    = string
  default = "eastus"
}
variable "prefix" {
  type    = string
  default = "portfolio-hubspoke"
}
provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}
locals {
  networks = {
    hub   = { range = "10.60.0.0/16", subnet = "10.60.1.0/24" }
    spoke = { range = "10.61.0.0/16", subnet = "10.61.1.0/24" }
  }
  tags = { purpose = "portfolio-lab", managed_by = "terraform" }
}
resource "azurerm_resource_group" "lab" {
  name     = "rg-${var.prefix}"
  location = var.location
  tags     = local.tags
}
resource "azurerm_virtual_network" "network" {
  for_each            = local.networks
  name                = "${var.prefix}-${each.key}"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = [each.value.range]
  tags                = local.tags
}
resource "azurerm_subnet" "workload" {
  for_each                        = local.networks
  name                            = "${each.key}-services"
  resource_group_name             = azurerm_resource_group.lab.name
  virtual_network_name            = azurerm_virtual_network.network[each.key].name
  address_prefixes                = [each.value.subnet]
  default_outbound_access_enabled = false
}
resource "azurerm_virtual_network_peering" "peer" {
  for_each                     = { hub = "spoke", spoke = "hub" }
  name                         = "${each.key}-to-${each.value}"
  resource_group_name          = azurerm_resource_group.lab.name
  virtual_network_name         = azurerm_virtual_network.network[each.key].name
  remote_virtual_network_id    = azurerm_virtual_network.network[each.value].id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = false
  allow_gateway_transit        = false
  use_remote_gateways          = false
}
resource "azurerm_network_security_group" "spoke" {
  name                = "nsg-${var.prefix}-spoke"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = local.tags
  security_rule {
    name                       = "allow-hub-https"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = local.networks.hub.subnet
    destination_address_prefix = local.networks.spoke.subnet
  }
  security_rule {
    name                       = "deny-other-inbound"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}
resource "azurerm_subnet_network_security_group_association" "spoke" {
  subnet_id                 = azurerm_subnet.workload["spoke"].id
  network_security_group_id = azurerm_network_security_group.spoke.id
}
resource "azurerm_log_analytics_workspace" "lab" {
  name                = "law-${var.prefix}"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.tags
}
output "network_ids" {
  value = { for k, v in azurerm_virtual_network.network : k => v.id }
}
output "workspace_id" {
  value = azurerm_log_analytics_workspace.lab.id
}
