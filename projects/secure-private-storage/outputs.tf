output "storage_account_id" {
  value = azurerm_storage_account.blob.id
}

output "blob_endpoint" {
  value = azurerm_storage_account.blob.primary_blob_endpoint
}

output "workload_subnet_id" {
  value = azurerm_subnet.workload.id
}

output "log_analytics_workspace_id" {
  value = azurerm_log_analytics_workspace.lab.id
}
