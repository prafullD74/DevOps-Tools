resource "azurerm_resource_group" "rg" {
  name     = "my-first-web-deply-001"
  location = "centralindia"
}

resource "azurerm_user_assigned_identity" "luxappname" {
  name                = "linuxwebapp1963"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
}

data "azurerm_container_registry" "acr" {
  name                = "acrprafull963"
  resource_group_name = "Remote-State-Storage-Github-Action"
}

resource "azurerm_service_plan" "asp" {
  name                = "mywebappasp1"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  os_type             = "Linux" # "Windows" for Windows Web App.
  sku_name            = "F1"    # (Free tier) on azurerm_service_plan—costs ₹0/month (up to 10 apps, 1 GB storage, 60 CPU minutes/day)
}

resource "azurerm_linux_web_app" "lnxweb" {
  name                = "pythonwebapp1963"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  service_plan_id     = azurerm_service_plan.asp.id
  https_only          = true
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.luxappname.id]
  }

  site_config {
    minimum_tls_version                           = "1.2"
    always_on                                     = false
    container_registry_use_managed_identity       = true
    container_registry_managed_identity_client_id = azurerm_user_assigned_identity.luxappname.client_id
    application_stack {
      docker_image_name   = "python-demo:latest"
      docker_registry_url = "https://${data.azurerm_container_registry.acr.login_server}"
    }
  }

  app_settings = {
    "WEBSITES_PORT" = "5000"
  }

  # depends_on = [azurerm_role_assignment.acrpull]
  depends_on = [time_sleep.wait_for_rbac]
}

resource "azurerm_role_assignment" "acrpull" {
  role_definition_name = "AcrPull"
  scope                = data.azurerm_container_registry.acr.id
  principal_id         = azurerm_user_assigned_identity.luxappname.principal_id
}

resource "time_sleep" "wait_for_rbac" {
  create_duration = "30s"
  depends_on      = [azurerm_role_assignment.acrpull]
}

output "domainadd" {
  value = "https://${azurerm_linux_web_app.lnxweb.default_hostname}"
}

output "login_server" {
  value = data.azurerm_container_registry.acr.login_server
}