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
  name     = "staticwebappasia9631-rg"
  location = "eastus2"

  tags = {
    Environment = "Terraform Getting Started"
    Team        = "Learning"
  }
}

resource "azurerm_static_web_app" "swa" {
  name                = "swaforthetesting963"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku_tier            = "Free" # Possible values are `Free` or `Standard`. Defaults to `Free`.
  sku_size            = "Free" # Possible values are `Free` or `Standard`. Defaults to `Free`.
#   identity {
#     type = "SystemAssigned"
#   }
  app_settings = {}
}

output "static_web_app_url" {
  description = "Default URL of the Static Web App"
  value       = "https://${azurerm_static_web_app.swa.default_host_name}"
}