locals {
  nsg_rules = {
    100 = 22
    101 = 80
    102 = 443
  }
}

resource "azurerm_resource_group" "rg" {
  name     = "my-first-nsg-rg-101"
  location = "Central India"
}

resource "azurerm_network_security_group" "nsg" {
  name                = "test001nsg101"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location

  dynamic "security_rule" {
    for_each = local.nsg_rules
    content {
      name                       = "rule-${security_rule.key}"
      priority                   = security_rule.key
      direction                  = "Inbound"
      access                     = security_rule.value == 22 ? "Deny" : "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = security_rule.value
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  }
}