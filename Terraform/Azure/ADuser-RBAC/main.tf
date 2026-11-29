terraform {
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "~> 5.0.0" }
    azuread = { source = "hashicorp/azuread", version = "~> 3.1.0" }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

provider "azuread" {
  tenant_id = "617c2b5f-beed-4eee-b73f-cb72c7ff6b2b"
}

variable "subscription_id" { type = string }

variable "user_password" {
  type      = string
  sensitive = true
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-rbac-test"
  location = "centralindia"
}

# https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment

locals {
  test_user_object_id = "e967c262-828c-4901-8bba-46583cbf206b"
}

resource "azurerm_role_assignment" "reader" {
  scope                = azurerm_resource_group.rg.id
  role_definition_name = "Reader"
  principal_id         = local.test_user_object_id
  principal_type       = "User"
}


