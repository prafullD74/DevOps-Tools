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
  name     = "flexsql-rg-india"
  location = "southeastasia"

  tags = {
    Environment = "Terraform Getting Started"
    Team        = "Learning"
  }
}

resource "azurerm_virtual_network" "vnet" {
  name                = "flexsql-vnet"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "sbnet" {
  name                 = "flexsql-sn"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.2.0/24"]
  service_endpoint {
    service = "Microsoft.Storage"
  }
  delegation {
    name = "fs"
    service_delegation {
      name = "Microsoft.DBforPostgreSQL/flexibleServers"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
      ]
    }
  }
}
resource "azurerm_private_dns_zone" "pvtdns" {
  name                = "pvtdns.postgres.database.azure.com"
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "pvtdzo" {
  name                = "pvtVnetZone.com"
  private_dns_zone_id = azurerm_private_dns_zone.pvtdns.id
  virtual_network_id  = azurerm_virtual_network.vnet.id
  depends_on          = [azurerm_subnet.sbnet]
}

resource "azurerm_postgresql_flexible_server" "flexsql" {
  name                          = "test1psqlflexibleserver"
  resource_group_name           = azurerm_resource_group.rg.name
  location                      = azurerm_resource_group.rg.location
  version                       = "18"
  delegated_subnet_id           = azurerm_subnet.sbnet.id
  private_dns_zone_id           = azurerm_private_dns_zone.pvtdns.id
  public_network_access_enabled = false
  administrator_login           = "psqladmin"
  administrator_password        = "H@Sh1CoR3!"
  zone                          = "1"

  storage_mb   = 32768 # 32 GB
  storage_tier = "P4"

  sku_name   = "B_Standard_B1ms"
  depends_on = [azurerm_private_dns_zone_virtual_network_link.pvtdzo]

  backup_retention_days        = 7     # The backup retention days for the PostgreSQL Flexible Server. Possible values are between 7 and 35 days.
  geo_redundant_backup_enabled = false # Defaults to `false`.

}

