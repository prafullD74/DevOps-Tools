resource "azurerm_resource_group" "rg" {
  name     = "sa-test1-rg-009"
  location = "central india"
}

module "sa" {
  source                   = "../modules/storage_account"
  name                     = "storageacctestmodule1"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}