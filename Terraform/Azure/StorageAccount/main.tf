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
  name     = "storageacc-rg-india"
  location = "centralindia"

  tags = {
    Environment = "Terraform Getting Started"
    Team        = "Learning"
  }
}

# [azurerm_storage_account] - (https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_account)

resource "azurerm_storage_account" "sa" {
  name                     = "myfirstsawithtf"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

# Standard storage account type for blobs, file shares, queues, and tables. Recommended for most scenarios that use Azure Storage. If you want support for network file system (NFS) in Azure Files, use the premium file shares account type.

