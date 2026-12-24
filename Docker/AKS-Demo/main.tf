resource "azurerm_resource_group" "rg" {
  name     = "rg-aks-demo"
  location = "centralindia"
}

resource "azurerm_kubernetes_cluster" "aks" {
  name                = "aks-practice-demo-1"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  dns_prefix          = "practiceaks1"
  sku_tier            = "Free"
  node_provisioning_profile {
    mode = "Manual"
  }
  default_node_pool {
    name       = "default"
    node_count = 1
    vm_size    = "Standard_D2s_v4"
    # zones      = ["2"]
  }
  identity {
    type = "SystemAssigned"
  }
  tags = {
    Environment = "learning"
  }
}

data "azurerm_container_registry" "acr" {
  resource_group_name = "Remote-State-Storage-Github-Action"
  name                = "acrprafull963"
}

resource "azurerm_role_assignment" "aksrbac" {
  role_definition_name = "AcrPull"
  scope                = data.azurerm_container_registry.acr.id
  principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}

output "client_certificate" {
  value     = azurerm_kubernetes_cluster.aks.kube_config[0].client_certificate
  sensitive = true
}

output "kube_config" {
  value = azurerm_kubernetes_cluster.aks.kube_config_raw

  sensitive = true
}