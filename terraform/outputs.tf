output "public_ip_address" {
  description = "Publiczny adres IP maszyny w Azure"
  value       = azurerm_public_ip.pip.ip_address
}

output "ssh_command" {
  description = "Gotowa komenda do połączenia z serwerem"
  value       = "ssh -i ~/.ssh/azure_cloud_key ${var.admin_username}@${azurerm_public_ip.pip.ip_address}"
}

output "storage_account_name" {
  description = "Wygenerowana nazwa konta Storage na backupy"
  value       = azurerm_storage_account.storage.name
}