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
  access_tier              = "Hot"
}

resource "azurerm_storage_container" "cn" {
  name                  = "conatiner1"
  storage_account_id    = azurerm_storage_account.sa.id
  container_access_type = "private"
}

# https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_blob#example-usage

resource "azurerm_storage_blob" "blob" {
  name                 = "myblobfile.zip"
  storage_container_id = azurerm_storage_container.cn.id
  type                 = "Block"
  source_content       = "Hello from Terraform Blob!"
}

# https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_queue

resource "azurerm_storage_queue" "qu" {
  name               = "mysamplequeue"
  storage_account_id = azurerm_storage_account.sa.id
}

# https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_share_file

resource "azurerm_storage_share" "file" {
  name               = "sharename"
  storage_account_id = azurerm_storage_account.sa.id
  quota              = 5
}

# quota is the maximum storage capacity limit (in gigabytes / GB) that you allow the file share to hold
# https://registry.terraform.io/providers/hashicorp/azurerm/1.44.0/docs/resources/storage_share#quota-1

resource "azurerm_storage_share_file" "shfile" {
  name              = "myfile.zip"
  storage_share_url = azurerm_storage_share.file.url
  source_content    = "Hello from Terraform File Share!"
}

# https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_table

resource "azurerm_storage_table" "tb" {
  name               = "myfirsttable"
  storage_account_id = azurerm_storage_account.sa.id
}


# source argument looks for actual files (some-local-file.zip and some-lo-file.zip) on your computer inside your current folder 