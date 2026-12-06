resource "azurerm_resource_group" "rg" {
  name     = "github-workflow-test"
  location = "centralindia"

  tags = {
    Environment = "Production"
  }
}
