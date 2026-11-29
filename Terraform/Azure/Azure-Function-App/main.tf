terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = "f3075d49-4d09-4aee-89fc-e0947e22bc03"
}

resource "azurerm_resource_group" "rg" {
  name     = "func-app-rg-india"
  location = "southindia"

  tags = {
    Environment = "Terraform Getting Started"
    Team        = "Learning"
  }
}

resource "azurerm_storage_account" "sa" {
  name                     = "funcappsa09876"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_service_plan" "func-asp" {
  name                = "func-asp-09876"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  os_type             = "Windows"
  sku_name            = "Y1"
}

resource "azurerm_windows_function_app" "winfunc" {
  name                          = "winfuncapp09876"
  resource_group_name           = azurerm_resource_group.rg.name
  location                      = azurerm_resource_group.rg.location
  storage_account_name          = azurerm_storage_account.sa.name
  storage_account_access_key    = azurerm_storage_account.sa.primary_access_key
  service_plan_id               = azurerm_service_plan.func-asp.id
  https_only                    = "true"
  public_network_access_enabled = "false" # Should public network access be enabled for the Function App. Defaults to true.

  site_config {}
}