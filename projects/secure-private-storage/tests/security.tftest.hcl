mock_provider "azurerm" {}

run "private_blob_controls" {
  command = plan

  variables {
    subscription_id = "00000000-0000-0000-0000-000000000000"
    storage_name    = "examplelabstorage01"
  }

  assert {
    condition     = azurerm_storage_account.blob.public_network_access_enabled == false
    error_message = "Public network access must be denied."
  }

  assert {
    condition     = azurerm_storage_account.blob.shared_access_key_enabled == false
    error_message = "Account-key authentication must be disabled."
  }

  assert {
    condition     = azurerm_storage_account.blob.https_traffic_only_enabled && azurerm_storage_account.blob.min_tls_version == "TLS1_2"
    error_message = "Require HTTPS with at least TLS 1.2."
  }

  assert {
    condition     = azurerm_storage_account.blob.allow_nested_items_to_be_public == false
    error_message = "Anonymous blob access must be disabled."
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.blob.enabled_log) == 3
    error_message = "Blob read, write and delete auditing must be configured."
  }
}
