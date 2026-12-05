terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "Remote-State-Storage-Github-Action"
    storage_account_name = "githubpipelinewithtf"
    container_name       = "tfstate"
    key                  = "github-actions-demo.terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
  subscription_id = "f3075d49-4d09-4aee-89fc-e0947e22bc03"
}

