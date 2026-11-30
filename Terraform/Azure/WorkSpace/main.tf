locals {
  account_tier_map = {
    dev  = "Standard"
    prod = "Standard"
  }
  replication_map = {
    dev  = "LRS"
    prod = "GRS"
  }
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-storage-${terraform.workspace}"
  location = "central india"
}

module "sa" {
  source                   = "../modules/storage_account"
  name                     = "satest963${terraform.workspace}"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = lookup(local.account_tier_map, terraform.workspace, "Standard")
  account_replication_type = lookup(local.replication_map, terraform.workspace, "LRS")
}

# account_replication_type = lookup(local.replication_map, terraform.workspace, "LRS") (notice there are no quotes around lookup(...) because it is a Terraform function, not plain text).