terraform {
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "~> 5.0.0" }
  }
}

provider "azurerm" {
  features {}
  subscription_id = "f3075d49-4d09-4aee-89fc-e0947e22bc03"
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-rbac-test"
  location = "centralindia"
}

# Uses Azure Subscription permissions instead of Entra ID directory permissions
resource "azurerm_user_assigned_identity" "test_identity" {
  name                = "id-rbac-test"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
}

resource "azurerm_role_assignment" "reader" {
  scope                = azurerm_resource_group.rg.id
  role_definition_name = "Reader"
  principal_id         = azurerm_user_assigned_identity.test_identity.principal_id
  principal_type       = "ServicePrincipal"
}
