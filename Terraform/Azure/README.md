# [Azure](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
1. [azurerm_resource_group](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group)
2. 

### Advantages
1. Using Terraform has several advantages over manually managing your infrastructure:
   - Terraform can manage infrastructure on multiple cloud platforms.
   - The human-readable configuration language helps you write infrastructure code quickly.
   - Terraform's state allows you to track resource changes throughout your deployments.
   - You can commit your configurations to version control to safely collaborate on infrastructure.
### [Installation and configuration of Terraform](https://learn.microsoft.com/en-us/azure/developer/terraform/quickstart-configure)
### Package Manager
[Chocolatey](https://chocolatey.org/) is a free and open-source package management system for Windows. If you have Chocolatey installed, use it to install Terraform from your command line.
```bash
choco install terraform
```
### [Install the Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli-windows?view=azure-cli-latest&pivots=msi#microsoft-installer-msi)
> [Enable tab completion in PowerShell](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli-windows?view=azure-cli-latest&pivots=msi#microsoft-installer-msi)
```powershell
az upgrade
```
### [Authenticate](https://learn.microsoft.com/en-us/azure/developer/terraform/authenticate-to-azure?tabs=bash#2-authenticate-terraform-to-azure)
- Terraform only supports authenticating to Azure with the Azure CLI. Authenticating using Azure PowerShell isn't supported.
```powershell
az login
az account set --subscription "my-subscription-id"
```
- A [Service Principal](https://learn.microsoft.com/en-us/cli/azure/azure-cli-sp-tutorial-1?view=azure-cli-latest&tabs=powershell#create-a-service-principal-with-role-and-scope) is an application within Azure Active Directory with the authentication tokens Terraform needs to perform actions on your behalf.
```powershell
az ad sp create-for-rbac --role="Contributor" --scopes="/subscriptions/<SUBSCRIPTION_ID>"
```
### [Authenticate to Azure with service principal](https://learn.microsoft.com/en-us/azure/developer/terraform/authenticate-to-azure-with-service-principle?tabs=azure-powershell)
For security reasons, we suggest not storing credentials in the provider block. [Azure provider documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/guides/service_principal_client_secret#creating-a-service-principal-using-the-azure-cli)
```powershell
$env:ARM_CLIENT_ID="<service_principal_app_id>"
$env:ARM_SUBSCRIPTION_ID="<azure_subscription_id>"
$env:ARM_TENANT_ID="<azure_subscription_tenant_id>"
$env:ARM_CLIENT_SECRET="<service_principal_password>"
```
#### version control systems (VCSs)
- Create a folder called `Create-azure-resources`.
  ```powershell
  New-Item -Path "c:\" -Name "Create-azure-resources" -ItemType "directory"
  ```
### Terraform
- The `azurerm` provider's source is defined as `hashicorp/azurerm`, which is shorthand for `registry.terraform.io/hashicorp/azurerm`.
- The `version` attribute is optional, but recommended to lock the provider version; Without it, Terraform will always use the latest version of the provider, which may introduce breaking changes.
- [Remote stage storage](https://developer.hashicorp.com/terraform/tutorials/cloud/cloud-migrate)
- 
---
# Terraform on Azure: Configuration Notes & Interview Guide

All hands-on Terraform configurations, modules, and labs created during this learning journey are available in the GitHub repository below:

🔗 **Repository Link:** [prafullD74/DevOps-Tools — Terraform/Azure](https://github.com/prafullD74/DevOps-Tools/tree/main/Terraform/Azure)

---

## Quick Index of Labs & Folders in Repository

* **Core Resources:**
  * [ResourceGroup](https://github.com) | [VNet](https://github.com) | [Linuxcompute](https://github.com) | [Windowscompute](https://github.com) | [KeyVault](https://github.com)
* **Storage Account Labs:**
  * [StorageAccount](https://github.com) | [SA-with-Container](https://github.com) | [SA-with-BFQT](https://github.com) | [SA-Static-Website](https://github.com)
* **PaaS & AI Services:**
  * [Azure-Web-App-(App-Service)](https://github.com) | [Azure-Static-Web-App](https://github.com) | [Azure-Function-App](https://github.com) | [Azure-DB-for-PostgreSQL(Flexible-Server)](https://github.com) | [Azure AI Document Intelligence (Cognitive Services)](https://github.com)
* **Identity & Access (RBAC):**
  * [RBAC](https://github.com) | [ADuser-RBAC](https://github.com)
* **Architecture, Modules & State Management:**
  * [modules](https://github.com) | [SA-with-module](https://github.com) | [WorkSpace](https://github.com) | [Manage Environements with Folders](https://github.com) | [Remote State (backend azurerm) Configuration & Setup](https://github.com)
* **Companion Guides:**
  * [Managing-Multiple-Environments.md](https://github.com) | [Terraform Remote State.md](https://github.com)

---

## Core Terraform & Azure Rules

1. **`.id` vs. `.name` Rule:** Whenever a Terraform argument ends in `_id` (such as `service_plan_id`, `subnet_id`, or `storage_account_id`), Azure expects the full **8-segment Resource Manager ID** (`/subscriptions/.../serverFarms/mywebappasp1`), which comes from `.id`.
2. Only arguments ending in `_name` (such as `resource_group_name`) accept the short string `.name`.

---

## Identity & Access Management (Entra ID & RBAC)

Assigns a given Principal (User, Group, or Service Principal) to a given Role using [azurerm_role_assignment](https://terraform.io).

```hcl
resource "azurerm_role_assignment" "reader" {
  scope                = azurerm_resource_group.rg.id
  role_definition_name = "Reader"
  principal_id         = azurerm_user_assigned_identity.test_identity.principal_id
}
```

### Useful Entra ID & RBAC Azure CLI Commands

1. **Check which Entra ID directory roles you have:**
   ```powershell
   az rest --method get --url "https://microsoft.com" --query "value[].displayName" -o tsv
   ```
2. **Create a user from CLI & assign Subscription RBAC role:**
   ```powershell
   az ad user create --display-name "Test User 1" --user-principal-name "testuser1@://onmicrosoft.com" --password "ChangeMe#2026!x" --force-change-password-next-sign-in true

   az role assignment create --assignee "2f1d7580-d55a-4fa1-ae83-36acc5e88fe6" --role "User Access Administrator" --scope "/subscriptions/f3075d49-4d09-4aee-89fc-e0947e22bc03"
   ```
3. **Delete a test user:**
   ```powershell
   az ad user delete --id testuser1@://onmicrosoft.com
   ```
4. **Get Object ID for a Specific User ([az ad user](https://microsoft.com)):**
   ```powershell
   az ad user show --id "user@contoso.com" --query "id" --output tsv
   ```
5. **Get Object ID for the Currently Logged-in User:**
   ```powershell
   az ad signed-in-user show --query "id" --output tsv
   ```

> **Interview Note:** Service Principals creating RBAC role assignments require **User Access Administrator** (or **Owner**) permissions (`Microsoft.Authorization/roleAssignments/write`). **Contributor** alone can create resources, but cannot assign permissions.

---

## 1. Resource Group

* **Terraform Doc:** [azurerm_resource_group](https://terraform.io)
* **Key Details:**
  * Every Azure resource must belong to a Resource Group.
  * Child resources inherit location via `location = azurerm_resource_group.rg.location` and group membership via `resource_group_name = azurerm_resource_group.rg.name`.
  * **Interview Note:** Deleting a Resource Group deletes all resources inside it. Use `lifecycle { prevent_destroy = true }` in production to protect critical Resource Groups.

---

## 2. Virtual Network (VNet & Subnets)

* **Terraform Docs:** [azurerm_virtual_network](https://terraform.io) | [azurerm_subnet](https://terraform.io)
* **Key Details:**
  * Define non-overlapping CIDR address spaces (e.g., VNet `10.0.0.0/16` with Subnet `10.0.1.0/24`).
  * Azure reserves **5 IP addresses** in every subnet (`.0` Network, `.1` Default Gateway, `.2` & `.3` Azure DNS, and `.255` Broadcast).

---

## 3. Storage Account

* **Terraform Docs:** [azurerm_storage_account](https://terraform.io) | [Configure Azure Files using Terraform](https://microsoft.com)
* **Key Details:**
  1. Storage Account names must be **3 to 24 characters**, globally unique across Azure, and contain **only lowercase letters and numbers** (no hyphens).
  2. **SKU Replication Rule:** In Azure, **Premium** Storage Accounts (`StorageV2`) only support **`LRS` or `ZRS`**—Azure does not allow `GRS` with the `Premium` tier. For `prod`, either pair `Standard` with `GRS` or `Premium` with `LRS`.
  3. **Static Website Hosting:** Enabling `azurerm_storage_account_static_website` automatically creates the special **`$web`** container behind the scenes.

---

## 4. Virtual Machines (Linux & Windows Compute)

* **Terraform Docs:** [azurerm_linux_virtual_machine](https://terraform.io) | [azurerm_windows_virtual_machine](https://terraform.io)
* **Key Details:**
  1. Requires a **VNet**, **Subnet**, **Network Interface (`azurerm_network_interface`)**, and optionally a **Public IP** + **NSG** (Port `22` for SSH, Port `3389` for RDP).
  2. **Linux Password Auth:** By default, SSH keys are required; to allow password login, explicitly set `disable_password_authentication = false` alongside `admin_password`.
  3. **Quota & SKU Troubleshooting CLI Commands:**
     ```powershell
     # Check approved vCPU limits per VM family in a region
     az vm list-usage --location centralindia -o table

     # Check available VM SKUs and zone restrictions
     az vm list-skus -l centralindia --zone --size Standard_B -o table
     ```

---

## 5. Key Vault ([azurerm_key_vault](https://terraform.io))

This configuration sets up the Azure provider's Key Vault deletion behavior (so destroyed vaults are permanently wiped rather than left in a recoverable state) and fetches your current Azure login details (`tenant_id` and `object_id`) needed to grant yourself permissions on that Key Vault.

### 1. The `provider "azurerm"` & `key_vault` Features Block

```hcl
provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = true
    }
  }
}
```



resource "azurerm_resource_group" "rg" {
  name     = "myTFResourceGroup"
  location = "westus2"
}
```
