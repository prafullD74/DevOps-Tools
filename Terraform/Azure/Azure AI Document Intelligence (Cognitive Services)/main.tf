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
  name     = "docintell-rg-india"
  location = "CentralIndia"

  tags = {
    Environment = "Terraform Getting Started"
    Team        = "Learning"
  }
}

resource "azurerm_cognitive_account" "docintel" {
  name                = "docinterlligence09876"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  kind                = "FormRecognizer"
  sku_name            = "F0" # Limited to 1 instance per subscription per region, 500 pages/month, and capped at 20 transactions per minute (TPS).
}
