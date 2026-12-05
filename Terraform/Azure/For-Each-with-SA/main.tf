resource "azurerm_resource_group" "rg" {
  name     = "my-rg-india-001"
  location = "Central India"

  lifecycle {
    ignore_changes = [tags]
  }
}

resource "azurerm_storage_account" "sa" {
  for_each                 = toset(["logs9631", "backups9631", "uploads9631"])
  name                     = each.key
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_account" "san" {
  for_each = tomap({
    "logs96319"    = "LRS"
    "backups96319" = "GRS"
    "uploads96319" = "ZRS"
  })
  name                     = each.key
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = each.value
}