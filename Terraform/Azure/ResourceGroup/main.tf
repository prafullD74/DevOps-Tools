# Configure the Azure provider

# The terraform {} block contains Terraform settings, including the required providers Terraform will use to provision your infrastructure. 
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>5.0.0"
    }
  }
}


# The provider block configures the specified provider, in this case azurerm. A provider is a plugin that Terraform uses to create and manage your resources.

provider "azurerm" {
  features {}
  subscription_id = "f3075d49-4d09-4aee-89fc-e0947e22bc03"
}

# Use resource blocks to define components of your infrastructure.
# resource type is azurerm_resource_group and the name is rg. The prefix of the type maps to the name of the provider.
resource "azurerm_resource_group" "rg" {
  name     = "myTFResourceGroup"
  location = "centralindia"
}
