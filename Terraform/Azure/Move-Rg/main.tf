resource "azurerm_resource_group" "new_rg" {
  name     = "rg-refactor-test"
  location = "Central India"
}

moved {
  from = azurerm_resource_group.rg
  to = azurerm_resource_group.new_rg
}