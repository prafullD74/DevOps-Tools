# [Azure](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

## Terrafrom

- The `azurerm` provider's source is defined as `hashicorp/azurerm`, which is shorthand for `registry.terraform.io/hashicorp/azurerm`.
- The `version` attribute is optional, but recommended to lock the provider version; Without it, Terraform will always use the latest version of the provider, which may introduce breaking changes.
- [Remote stage storage](https://developer.hashicorp.com/terraform/tutorials/cloud/cloud-migrate)
 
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

---
# Terraform on Azure: Configuration Notes & Interview Guide

All hands-on Terraform configurations, modules, and labs created during this learning journey are available in the GitHub repository below:

🔗 **Repository Link:** [prafullD74/DevOps-Tools — Terraform/Azure](https://github.com/prafullD74/DevOps-Tools/tree/main/Terraform/Azure)

---

## Quick Index of Labs & Folders in Repository

* **Core Resources:**
  * [ResourceGroup](./ResourceGroup) | [VNet](./VNet) | [Linuxcompute](./Linuxcompute) | [Windowscompute](./Windowscompute) | [KeyVault](./KeyVault)
* **Storage Account Labs:**
  * [StorageAccount](./StorageAccount) | [SA-with-Container](./SA-with-Container) | [SA-with-BFQT](./SA-with-BFQT) | [SA-Static-Website](./SA-Static-Website)
* **PaaS & AI Services:**
  * [Azure-Web-App-(App-Service)](./Azure-Web-App-%28App-Service%29) | [Azure-Static-Web-App](./Azure-Static-Web-App) | [Azure-Function-App](./Azure-Function-App) | [Azure-DB-for-PostgreSQL(Flexible-Server)](./Azure-DB-for-PostgreSQL%28Flexible-Server%29) | [Azure AI Document Intelligence (Cognitive Services)](/Azure%20AI%20Document%20Intelligence%20%28Cognitive%20Services%29)
* **Identity & Access (RBAC):**
  * [RBAC](./RBAC) | [ADuser-RBAC](./ADuser-RBAC)
* **Architecture, Modules & State Management:**
  * [modules](./modules) | [SA-with-module](/SA-with-module) | [WorkSpace](./WorkSpace) | [Manage Environements with Folders](./Manage%20Environements%20with%20Folders) | [Remote State (backend azurerm) Configuration & Setup](./Remote%20State%20%28backend%20azurerm%29%20Configuration%20%26%20Setup)
* **Companion Guides:**
  * [Managing-Multiple-Environments.md](./Managing-Multiple-Environments.md) | [Terraform Remote State.md](./Terraform%20Remote%20State.md)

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

> Assigns a given Principal (User or Group) to a given Role. [azurerm_role_assignment](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) 

1. **Check which Entra ID directory roles you have:**

   ```powershell
   az rest --method get --url "https://graph.microsoft.com/v1.0/me/memberOf" --query "value[].displayName" -o tsv
   ```
2. **Create required user from cli**

   ```powershell
   az ad user create --display-name "Test User 1" --user-principal-name "testuser1@prafull74live.onmicrosoft.com" --password "ChangeMe#2026!x" --force-change-password-next-sign-in true
   ```

   ```powershell
   az role assignment create --assignee "2f1d7580-d55a-4fa1-ae83-36acc5e88fe6" --role "User Access Administrator" --scope "/subscriptions/f3075d49-4d09-4aee-89fc-e0947e22bc03"
   ```

3. **Delete it again**

   ```powershell
   az ad user delete --id testuser1@prafull74live.onmicrosoft.com
   ```

4. **Get Object ID for a Specific User** [az ad user](https://learn.microsoft.com/en-us/cli/azure/ad/user?view=azure-cli-latest)

   ```powershell
   az ad user show --id "user@contoso.com" --query "id" --output tsv
   ```

5. **Get Object ID for the Currently Logged-in User**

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

1. **Terraform Docs:** [azurerm_storage_account](https://terraform.io) | [Configure Azure Files using Terraform](https://microsoft.com)
2. **Key Details:**
   1. Storage Account names must be **3 to 24 characters**, globally unique across Azure, and contain **only lowercase letters and numbers** (no hyphens).
   2. **SKU Replication Rule:** In Azure, **Premium** Storage Accounts (`StorageV2`) only support **`LRS` or `ZRS`**—Azure does not allow `GRS` with the `Premium` tier. For `prod`, either pair `Standard` with `GRS` or `Premium` with `LRS`.
   3. **Static Website Hosting:** Enabling `azurerm_storage_account_static_website` automatically creates the special **`$web`** container behind the scenes.
3. [Configure Azure Files using Terraform](https://learn.microsoft.com/en-us/azure/developer/terraform/create-avd-azure-files-storage)
4. In Azure, Premium Storage Accounts (StorageV2) only support `LRS` or `ZRS` — Azure does not allow `GRS` with `Premium tier`, so terraform apply (or Azure validation) in prod would reject `Premium + GRS`. For `prod`, either keep `prod = "Standard"` with `GRS`, or keep `prod = "Premium"` with `LRS`.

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
## 5. Key Vault [azurerm_key_vault](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault)

This configuration sets up the Azure provider's Key Vault deletion behavior (so destroyed vaults are permanently wiped rather than left in a recoverable state) and fetches your current Azure login details (tenant_id and object_id) needed to grant yourself permissions on that Key Vault.

Here is the line-by-line breakdown of what each block does:

1. The provider "azurerm" & key_vault Features Block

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

    - By default, Azure Key Vault has a safety mechanism called Soft Delete: when you delete a Key Vault, Azure hides it in a "recycle bin" for 7–90 days instead of deleting it immediately. During that time, you cannot create a new Key Vault with the same name.
      1. purge_soft_delete_on_destroy = true
         - What it means: When you run terraform destroy, Terraform will permanently delete (purge) the Key Vault instead of leaving it in Azure's soft-delete recycle bin.
         - Why it matters for learning: Without this set to true, if you destroy and re-run terraform apply with the same Key Vault name, Azure will throw an error saying the name is already taken by a soft-deleted vault.
      2. recover_soft_deleted_key_vaults = true
         - What it means: If a Key Vault with that exact name is already sitting in your soft-delete recycle bin, Terraform will automatically restore and reuse it during terraform apply instead of failing.

2. The data "azurerm_client_config" Block

    ```hcl
    data "azurerm_client_config" "current" {}
    ```

    - What it means: A data block doesn't create anything—it reads existing information from Azure. Specifically, this reads the details of the account you are currently logged in with (az login).
    - What values it gives you: Once declared, you can reference three properties anywhere in your .tf file:
        1. `data.azurerm_client_config.current.tenant_id` — Your Microsoft Entra ID (Azure AD) Tenant ID.
        2. `data.azurerm_client_config.current.object_id` — Your specific user (or Service Principal) Object ID.
        3. `data.azurerm_client_config.current.subscription_id` — Your active Azure Subscription ID.
    - Why it is always paired with Key Vault: An Azure Key Vault requires a tenant_id to be created, and it requires your object_id in its access_policy (or RBAC role) so that you actually have permission to add or read secrets inside the vault you just created.

## 6. Azure Web App (App Service)

An Azure Web App requires two resources: an App Service Plan (which controls billing) and the Web App itself.

- [azurerm_service_plan](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/service_plan)
- [azurerm_linux_web_app](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/linux_web_app)
- [azurerm_windows_web_app](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/windows_web_app)
- [Create an App Service app by using a Terraform template](https://learn.microsoft.com/en-us/azure/app-service/provision-resource-terraform?tabs=linux)
- System-Assigned Managed Identity (`identity { type = "SystemAssigned" }`):
  - **Interview Scenario**: "How does your Web App securely connect to Azure Key Vault or PostgreSQL without storing passwords or connection strings in app_settings?" -> Using a Managed Identity + RBAC.
- Custom Tags & Outputs: Output default_hostname (prefixed with `https://`) so Terraform prints your live `*.azurewebsites.net` URL right after apply.
- azurerm_linux_web_app exports an attribute called `.default_hostname` (which returns `<your-app-name>.azurewebsites.net` without `https://`). So prepend https:// via String Interpolation: `"https://${azurerm_linux_web_app.<your_local_name>.default_hostname}"`
  
  ```hcl
   output "domainadd" {
   value = "https://${azurerm_linux_web_app.lnxweb.default_hostname}"
   }
   ```

### [site_config]

>`site_config` block controls the runtime environment, security protocols, and startup behavior of your web app.

1. `application_stack` (Nested Block — Required to run code)
   - Specify the exact language runtime your app uses (e.g., node_version = "24-lts", python_version = "3.12", or dotnet_version = "8.0").
   - **Interview Question**: "How do you deploy a containerized app vs. a code-based app in App Service?"
     - **Answer**: Inside `application_stack`, you either define a language version (`node_version`) or container registry details (`docker_image_name` + `docker_registry_url`).
2. `always_on`
   - Set `always_on = false` if you are using the Free (F1) or Shared (D1) tier.
   - **Interview Trap**: By default, App Service unloads idle web apps after 20 minutes of inactivity, causing a "cold start" delay on the next request. In production (B1 Basic tier and above), you `set always_on = true` to keep the app warm. However, if you `set always_on = true` on an F1 Free plan, Terraform apply will fail because Azure does not allow `always_on` on Free/Shared tiers.
3. `minimum_tls_version` (Security & Compliance)
   - Should be `"1.2"` (or `"1.3"`).
   - **Interview Question**: "How do you harden an Azure Web App for security?"
     - **Answer**: Enforce `minimum_tls_version = "1.2"` inside site_config, pair it with `https_only = true` at the top level of `azurerm_linux_web_app`, and disable FTPS (`ftps_state = "Disabled"`).
4. `health_check_path` (High Availability & Auto-Healing)
   - Should be `"/health"` (or `"/"` for a basic test).
   - **Interview Scenario**: "How does App Service know if one of your scaled-out instances is unhealthy and stop routing traffic to it?"
     - **Answer**: Setting health_check_path tells Azure to ping that endpoint every minute. If an instance returns non-200 status codes repeatedly, Azure removes it from the load balancer rotation and replaces it.
5. `app_command_line` (Optional Startup Script)
   - What to put: Leave omitted unless your app needs a custom startup command (e.g., `gunicorn --bind=0.0.0.0 --timeout 600 app:app` for Python or `pm2 serve` for Node).



## 6. Azure Web App (App Service)

An Azure Web App requires two resources: an App Service Plan (which controls compute and billing) and the Web App itself. [1]
• Terraform Docs: azurerm_service_plan | azurerm_linux_web_app | azurerm_windows_web_app [1]
• Microsoft Guide: Create an App Service app by using a Terraform template [1]
• Key Configuration & Interview Points:
	• System-Assigned Managed Identity (identity { type = "SystemAssigned" }):
		• Interview Scenario: "How does your Web App securely connect to Azure Key Vault or PostgreSQL without storing passwords or connection strings in app_settings?" -> Using a Managed Identity + RBAC.
	• Live URL Output: azurerm_linux_web_app exports .default_hostname (which returns <your-app-name>.azurewebsites.net without https://). Prepend https:// using string interpolation: [1]
hcl
output "domainadd" {
  value = "https://${azurerm_linux_web_app.lnxweb.default_hostname}"
}
Use code with caution.

site_config Block Breakdown

The site_config block controls the runtime environment, security protocols, and startup behavior of your web app. [1]
1. application_stack (Nested Block — Required to run code)
	• Specify the exact language runtime (e.g., node_version = "24-lts", python_version = "3.12", or dotnet_version = "8.0").
	• Interview Question: "How do you deploy a containerized app vs. a code-based app in App Service?"
		• Answer: Inside application_stack, define either a language version (node_version) or container registry details (docker_image_name + docker_registry_url). [1]
2. always_on (Boolean)
	• Set always_on = false when using the Free (F1) or Shared (D1) tier.
	• Interview Trap: By default, App Service unloads idle web apps after 20 minutes of inactivity, causing a "cold start" delay. In production (B1 Basic tier and above), set always_on = true to keep the app warm. However, setting always_on = true on an F1 Free plan causes terraform apply to fail because Azure blocks always_on on Free/Shared tiers. [1]
3. minimum_tls_version (Security & Compliance)
	• Set to "1.2" (or "1.3").
	• Interview Question: "How do you harden an Azure Web App for security?"
		• Answer: Enforce minimum_tls_version = "1.2" inside site_config, pair it with https_only = true at the top level of azurerm_linux_web_app, and disable FTPS (ftps_state = "Disabled"). [1]
4. health_check_path (High Availability & Auto-Healing)
	• Set to "/health" (or "/" for basic testing).
	• Interview Scenario: "How does App Service know if one of your scaled-out instances is unhealthy and stop routing traffic to it?"
		• Answer: Setting health_check_path tells Azure to ping that endpoint every minute. If an instance returns non-200 status codes repeatedly, Azure removes it from the load balancer rotation and replaces it. [1]
5. app_command_line (Optional Startup Script)
	• Leave omitted unless your app needs a custom startup command (e.g., gunicorn --bind=0.0.0.0 --timeout 600 app:app for Python or pm2 serve for Node). [1]

7. Azure Static Web App

• Terraform Doc: azurerm_static_web_app
• Related Guides: Deploy GitLab repositories on Azure Static Web Apps | Deploy a static website on Azure Storage using Terraform
• Note: Managed Identities (identity block) cannot be used with the Free tier of Static Web Apps. [1]

Interview Takeaways

1. Static Web App vs. Storage Account Static Website ($web):
	• Storage Account ($web): Only serves static files (HTML/CSS/JS), has no built-in CI/CD, and requires Azure CDN/Front Door for custom SSL or global edge routing.
	• Azure Static Web App: Built for modern SPAs (React, Angular, Vue) and static generators; includes global CDN edge distribution, free automatic SSL certificates, GitHub Actions / Azure DevOps CI/CD integration, and built-in serverless APIs (managed Azure Functions). [1]
2. sku_tier = "Free" vs. "Standard":
	• Upgrade from Free to Standard when you need Managed Identity, Private Endpoints, custom authentication providers, or enterprise SLA guarantees. [1]
3. The api_key Attribute:
	• Marked as a (sensitive value) in Terraform outputs; this deployment token (AZURE_STATIC_WEB_APPS_API_TOKEN) is used by GitHub Actions/CI pipelines to push built frontend assets to the Static Web App. [1]

8. Azure Function App

A Function App requires three resources: a Storage Account, an App Service Plan, and the Function App resource itself. [1]
• Terraform Docs: azurerm_linux_function_app | azurerm_windows_function_app
• Microsoft Docs: Create and deploy Azure Functions resources from Terraform | Azure Functions hosting options | Premium plan instance SKUs [1]

Interview Takeaways

1. Why does an Azure Function App require a Storage Account?
	• Answer: Azure Functions uses Azure Storage internally to manage trigger locks (so multiple instances don't run the same scheduled Timer trigger simultaneously), store function code/keys, and log execution state. On Y1 Consumption plans, Azure Files on that storage account also mounts the function's file system. [1]
2. Consumption (Y1) vs. Elastic Premium (EP1) vs. Dedicated (B1/P1v3):
	• Y1 (Consumption): Scales to zero (₹0 when idle), max execution timeout of 5–10 minutes, experiences cold starts, and cannot connect to a private VNet.
	• EP1 (Elastic Premium): Pre-warmed instances (no cold starts), supports VNet Integration, and allows longer execution timeouts, billed continuously per second. [1]
3. Keyless Storage Connection (Security Best Practice):
	• Replace storage_account_access_key with storage_uses_managed_identity = true paired with a System-Assigned Managed Identity and the Storage Blob Data Owner RBAC role so no storage keys are exposed in app settings. [1]

9. Azure Database for PostgreSQL (Flexible Server)

• Terraform Doc: azurerm_postgresql_flexible_server [1]
• Cost-Safe Settings:
	• Compute SKU: Use sku_name = "B_Standard_B1ms" (Burstable, 1 vCPU, 2 GB RAM — ~₹1.50/hour). Avoid GP_ (General Purpose) or MO_ (Memory Optimized) in test labs.
	• Storage: Set storage_mb = 32768 (32 GB minimum).
	• Backup & HA: Keep backup_retention_days = 7, geo_redundant_backup_enabled = false, and omit high_availability (enabling HA doubles the cost). [1]

Check Available PostgreSQL SKUs via Azure CLI

```powershell

Check supported tiers (Burstable, GeneralPurpose, MemoryOptimized)

az postgres flexible-server list-skus --location centralindia --query "[0].supportedServerEditions[].name" -o tsv

List all SKUs with vCores, IOPS, and Memory

az postgres flexible-server list-skus --location centralindia --query "[0].supportedServerEditions[].supportedServerSkus[].{Name:name, vCores:vCores, IOPS:supportedIops, MemPerVcoreMB:supportedMemoryPerVcoreMb}" -o table

Filter Burstable SKUs only

az postgres flexible-server list-skus --location centralindia --query "[0].supportedServerEditions[?name=='Burstable'].supportedServerSkus[][].{Name:name, vCores:vCores, IOPS:supportedIops}" -o table
```

Interview Note

• Question: "When you deploy PostgreSQL Flexible Server with VNet integration, why is a Private DNS Zone mandatory?"
	• Answer: Because Azure assigns the database a private IP inside your delegated subnet, and the Private DNS Zone (*.postgres.database.azure.com) resolves the server's FQDN to that private IP so your Web App or VM inside the VNet can connect without traffic ever leaving the Azure backbone. [1]

10. Azure AI Document Intelligence (Cognitive Services)

In Terraform, Document Intelligence is provisioned using the generic Cognitive Account resource with kind = "FormRecognizer". [1]
• Terraform Doc: azurerm_cognitive_account [1]
• Cost-Safe Settings:
	• Set kind = "FormRecognizer" and sku_name = "F0" (Free tier — 500 pages/month at ₹0; or "S0" pay-per-page, which costs ₹0 when idle).
	• If custom_subdomain_name is omitted, Azure assigns a shared regional endpoint (https://microsoft.com). [1]

Interview Scenarios

1. Question: "How do you secure an Azure AI Document Intelligence endpoint so your Web App or Function App can call it without hardcoding API keys?"
	• Answer: Set custom_subdomain_name on azurerm_cognitive_account, disable key authentication (local_auth_enabled = false), and assign the Cognitive Services User RBAC role to your app's Managed Identity. [1]
2. Question: "When is custom_subdomain_name mandatory on an Azure Cognitive Services / AI resource?"
	• Answer: You must configure custom_subdomain_name (which creates https://<subdomain>://) whenever you want to use Microsoft Entra ID (Managed Identity / RBAC) authentication or Private Endpoints—regional endpoints only support API keys. [1]

11. Terraform Modules

A module is a collection of resources that Terraform manages together. Modularizing configurations standardizes infrastructure provisioning and eliminates code duplication. [1]
1. Root Module: The directory where you execute Terraform CLI commands (terraform init, plan, apply).
2. Child Module: Reusable folders (modules/storage_account/) containing main.tf, variables.tf, and outputs.tf called via module blocks. Never put provider blocks or run terraform apply inside a child module.
3. Interview Tip: Why keep the Resource Group in the root module rather than inside the Storage Account module? Because in real projects, multiple modules (Storage, VNet, Web App, Key Vault) all share the same Resource Group rather than creating isolated Resource Groups per resource. [1]

12. Multi-Environment Folder & Workspace Structures

(Full step-by-step code examples are available in Managing-Multiple-Environments.md.)

1. Workspaces vs. Separate Folders (Interview Comparison)

Question: "How do you manage multiple environments (Dev, QA, Prod) in Terraform—Workspaces or separate directories—and why?" [1]
• Use CLI Workspaces (terraform workspace) when:
	• All environments share the exact same infrastructure design, the same Azure subscription/credentials, and the same remote state backend.
	• You want lightweight, temporary environments (e.g., feature-branch testing). [1]
• Use Separate Folders (environments/dev, environments/prod) when:
	• prod and dev live in different Azure subscriptions (blast-radius isolation—the #1 enterprise best practice).
	• prod requires extra resources that dev doesn't (Private Endpoints, Geo-Replication, WAF, or RBAC locks).
	• You need separate CI/CD approval gates and isolated state files for prod vs. dev. [1]

2. Dynamic Environment Settings with locals & lookup()

Define a locals map of environment settings (dev = "LRS", prod = "GRS") and use lookup(local.replication_map, terraform.workspace, "LRS") to dynamically pass settings into your module. [1]

3. Variable Precedence Order (Lowest to Highest Priority)

1. default inside variables.tf (lowest)
2. terraform.tfvars (loaded automatically)
3. *.auto.tfvars (loaded automatically in alphabetical order)
4. -var-file="prod.tfvars" on the command line
5. -var="sa_name=..." on the command line (highest) [1]

13. Remote State Management (backend "azurerm")

(Full backend setup, CLI commands, and state-surgery Q&A are available in Terraform Remote State.md.)

1. How key = "dev.terraform.tfstate" Works

• In the backend "azurerm" block, key specifies the exact blob path and filename created inside your Azure Blob Storage container (tfstate).
• Running terraform init connects to your state Storage Account (tfstate963prafull) and creates the state file (dev.terraform.tfstate) remotely instead of locally on disk. [1]

2. Multi-Environment Isolation & State Protection (Interview Focus)

• Protect State from Corruption: Enable blob_properties { versioning_enabled = true } and Soft Delete on the state Storage Account so you can roll back terraform.tfstate if a bad apply corrupts it.
• Separate Keys in One Container: Store multiple state files inside one tfstate container using virtual folder prefixes (dev/storage.terraform.tfstate, prod/storage.terraform.tfstate, prod/vnet.terraform.tfstate).
• Partial Backend Configuration (-backend-config): Since var.* is not allowed inside backend blocks, omit key from provider.tf and pass it dynamically during initialization:
  bash terraform init -backend-config="key=dev.terraform.tfstate" terraform init -reconfigure -backend-config="key=prod.terraform.tfstate"   
• State Locking & Unlocking: Azure Blob Storage automatically places a Blob Lease on .tfstate during plan/apply to block concurrent writes. If a pipeline crashes mid-run, release the stuck lock with terraform force-unlock
```



resource "azurerm_resource_group" "rg" {
  name     = "myTFResourceGroup"
  location = "westus2"
}
```
