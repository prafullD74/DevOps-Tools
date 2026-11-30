resource "azurerm_resource_group" "rg" {
  name     = var.rg_name
  location = "central india"
}

module "sa" {
  source                   = "../modules/storage_account"
  name                     = var.sa_name
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = var.account_tier
  account_replication_type = var.account_replication_type
}

# account_replication_type = lookup(local.replication_map, terraform.workspace, "LRS") (notice there are no quotes around lookup(...) because it is a Terraform function, not plain text).