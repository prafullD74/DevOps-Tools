terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>5.0.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = "f3075d49-4d09-4aee-89fc-e0947e22bc03"
}

resource "azurerm_resource_group" "rg" {
  name     = "Vnet-rg-india"
  location = "centralindia"
  
  tags = {
    Environment = "Terraform Getting Started"
    Team = "Learning"
  }
}

# Azure automatically enables Network Watcher in a region the first time you create or update a VNet there. It creates:
# A resource group called `NetworkWatcherRG`
# A resource called `NetworkWatcher_centralindia` inside it

resource "azurerm_virtual_network" "vnet" {
  name                = "myTFvnet"
  address_space       = ["10.0.0.0/16"]
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
}

resource "azurerm_subnet" "subnet" {
  name                 = "myTFsubnet"
  address_prefixes     = ["10.0.1.0/24"]
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
}

