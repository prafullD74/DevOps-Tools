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
  name     = "mysargindia"
  location = "centralindia"

  tags = {
    Environement = "Learning"
  }

}

resource "azurerm_storage_account" "sa" {
  name                     = "sawithconatiner"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

# https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_account_static_website
# Check your static website configuration, live URL, and uploaded files directly inside your Storage Account in the Azure Portal under Data management > Static website.

resource "azurerm_storage_account_static_website" "web" {
  storage_account_id = azurerm_storage_account.sa.id
  error_404_document = "404_not_found.html"
  index_document     = "index.html"
}

resource "azurerm_storage_blob" "index" {
  name                 = "index.html"
  storage_container_id = "${azurerm_storage_account.sa.id}/blobServices/default/containers/$web"
  type                 = "Block"
  content_type         = "text/html"
  source_content       = "<h1>Hello from Terraform on Azure!</h1>"

  depends_on = [azurerm_storage_account_static_website.web]
}

resource "azurerm_storage_blob" "notfound" {
  name                 = "404_not_found.html"
  storage_container_id = "${azurerm_storage_account.sa.id}/blobServices/default/containers/$web"
  type                 = "Block"
  content_type         = "text/html"
  source_content       = "<h1>404 - Page not found</h1>"

  depends_on = [azurerm_storage_account_static_website.web]
}

output "website_url" {
  value = azurerm_storage_account.sa.primary_web_endpoint
}

# 1. When Terraform runs azurerm_storage_account_static_website.sw, Azure switches on the static website feature on your Storage Account.
# 2. As part of enabling that feature, Azure creates a special system container named $web automatically.

/*

data "azurerm_storage_container" "web" {
  name               = "$web"
  storage_account_id = azurerm_storage_account.sa.id

  # Wait until Azure finishes creating the $web container
  depends_on = [azurerm_storage_account_static_website.web]
}

data "azurerm_storage_container" "web" {
  name               = "$web"
  storage_account_id = azurerm_storage_account.sa.id
  depends_on         = [azurerm_storage_account_static_website.web]
}

resource "azurerm_storage_blob" "index" {
  name                 = "index.html"
  storage_container_id = data.azurerm_storage_container.web.id
  type                 = "Block"
  content_type         = "text/html"
  source_content       = "<h1>Hello from Terraform on Azure!</h1>"
}


*/