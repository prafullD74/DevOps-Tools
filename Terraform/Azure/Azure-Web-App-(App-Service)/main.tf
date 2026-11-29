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
  name     = "webapptest1"
  location = "CentralIndia"
}

resource "azurerm_service_plan" "asp" {
  name                = "mywebappasp1"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  os_type             = "Linux" # "Windows" for Windows Web App.
  sku_name            = "F1"    # (Free tier) on azurerm_service_plan—costs ₹0/month (up to 10 apps, 1 GB storage, 60 CPU minutes/day)
}

resource "azurerm_linux_web_app" "lnxweb" {
  name                = "linuxwebapp1963"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  service_plan_id     = azurerm_service_plan.asp.id
  https_only          = true

  site_config {
    minimum_tls_version = "1.2"
    always_on           = false
    application_stack {
      node_version = "24-lts"
    }
  }
}

output "domainadd" {
  value = "https://${azurerm_linux_web_app.lnxweb.default_hostname}"
}


