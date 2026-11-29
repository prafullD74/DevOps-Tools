output "storage_account" {
  description = "Storage account for Profiles"
  value       = azurerm_storage_account.sa.name
}

output "storage_account_id" {
  description = "The ID of the Storage Account."
  value       = azurerm_storage_account.sa.id
}