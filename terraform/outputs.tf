output "public_ip_address" {
  description = "Public IP address of the Ubuntu VM"
  value       = azurerm_public_ip.pip.ip_address
}

output "storage_account_name" {
  description = "Generated name of the Azure Storage Account for DB backups"
  value       = azurerm_storage_account.storage.name
}