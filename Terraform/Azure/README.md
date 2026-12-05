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

## 7. Azure Static Web App

1. [azurerm_static_web_app](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/static_web_app)
2. [Tutorial: Deploy GitLab repositories on Azure Static Web Apps](https://learn.microsoft.com/en-us/azure/static-web-apps/gitlab?tabs=vanilla-javascript)
3. [Quickstart: Deploy a static website on Azure Storage using Terraform](https://learn.microsoft.com/en-us/azure/storage/blobs/storage-quickstart-static-website-terraform?tabs=azure-cli)
4. Identities cannot be used with the Free tier of Static Web Apps
5. Quick Interview Takeaways from Your Static Web App Lab, keep these three common interview points in mind:
   1. Static Web App vs. Storage Account Static Website (which you built yesterday):
      - **Storage Account ($web)**: Only serves static files (HTML/CSS/JS), has no built-in CI/CD, and requires Azure CDN/Front Door for free custom SSL or global edge routing.
      - **Azure Static Web App**: Built specifically for modern SPAs (React, Angular, Vue) and static generators; includes global CDN edge distribution, free automatic SSL certificates, GitHub Actions / Azure DevOps CI/CD integration, and built-in serverless APIs (managed Azure Functions).
   2. **sku_tier = "Free" vs. "Standard"**:
      - In interviews, if asked when you would upgrade from Free to Standard, mention Managed Identity (identity block—which you noticed in your comments!), Private Endpoints, custom authentication providers, and SLA guarantees (those require Standard).
   3. The api_key Attribute:
      - Notice in your plan output that api_key was marked (sensitive value). That deployment token is what GitHub Actions uses (AZURE_STATIC_WEB_APPS_API_TOKEN) to push built frontend code into this Static Web App.

## 8. Azure Function App

> A Function App requires a Storage Account, a Service Plan and the Function App resource.

1. [azurerm_linux_function_app](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/linux_function_app)
2. [azurerm_windows_function_app](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/windows_function_app)
3. [Quickstart: Create and deploy Azure Functions resources from Terraform](https://learn.microsoft.com/en-us/azure/azure-functions/functions-create-first-function-terraform?tabs=core-tools&pivots=programming-language-python)
4. [Azure Functions hosting options](https://learn.microsoft.com/en-us/azure/azure-functions/functions-scale)
5. [Premium plan Available instance SKUs](https://learn.microsoft.com/en-us/azure/azure-functions/functions-premium-plan?tabs=portal#available-instance-skus)
6. Interview Takeaways from Function App Lab
   1. Why does an Azure Function App require a Storage Account (funcappsa09876)?
      - **Interview Answer**: Azure Functions uses Azure Storage internally to manage triggers (like Timer trigger locks so two instances don't run the same scheduled job twice), store function code/keys, and log execution state. (Note: On Y1 Consumption plans, Azure Files on that storage account is also used to mount the function's file system.)
   2. Consumption (Y1) vs. Elastic Premium (EP1) vs. Dedicated (B1/P1v3):
      - **Y1 (Consumption)**: Scales to zero (₹0 when idle), max execution timeout of 5–10 minutes, suffers from cold starts, and cannot connect to a private VNet.
      - **EP1 (Elastic Premium)**: Pre-warmed instances (eliminates cold starts), supports VNet Integration, and allows longer execution timeouts, billed continuously per second.
   3. Keyless Storage Connection (Security Best Practice):
      - In production interviews, mention replacing `storage_account_access_key` with `storage_uses_managed_identity = true` paired with a System-Assigned Managed Identity and the Storage Blob Data Owner RBAC role so no storage keys are stored in app settings.

## 9. Azure Database for PostgreSQL (Flexible Server)

1. [azurerm_postgresql_flexible_server](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/postgresql_flexible_server)
2. Compute SKU: Use `sku_name = "B_Standard_B1ms"` (Burstable, 1 vCPU, 2 GB RAM — ~₹1.50/hour). Avoid `GP_` (General Purpose) or `MO_` (Memory Optimized), which can cost ₹15–₹50+/hour.
3. Storage: Set `storage_mb = 32768` (32 GB, the minimum allowed).
4. Backup: Keep `backup_retention_days = 7` (minimum) and `geo_redundant_backup_enabled = false`.
5. High Availability: Omit the `high_availability` block completely (enabling HA doubles the cost).
6. Check Available PostgreSQL SKUs in Your Region via Azure CLI

   ```powershell
   az postgres flexible-server list-skus --location centralindia -o table | findstr /i "Burstable"
   ```

   1. Tiers available: 

      ```powershell
      az postgres flexible-server list-skus --location centralindia --query "[0].supportedServerEditions[].name" -o tsv
      ```

   2. All SKUs:

      ```powershell
      az postgres flexible-server list-skus --location centralindia --query "[0].supportedServerEditions[].supportedServerSkus[].{Name:name, vCores:vCores, IOPS:supportedIops, MemPerVcoreMB:supportedMemoryPerVcoreMb}" -o table
      ```

   3. Burstable only:

      ```powershell
      az postgres flexible-server list-skus --location centralindia --query "[0].supportedServerEditions[?name=='Burstable'].supportedServerSkus[][].{Name:name, vCores:vCores, IOPS:supportedIops}" -o table
      ```

7. Interview Note
   1. **Question**: "When you deploy PostgreSQL Flexible Server with VNet integration, why is a Private DNS Zone mandatory?"
      - **Answer**: Because Azure assigns the database a private IP inside your delegated subnet, and the Private DNS Zone resolves the server's FQDN (`<servername>.postgres.database.azure.com`) to that private IP so your Web App or VM inside the VNet can connect without traffic ever leaving the Azure backbone.

## 10. Azure AI Document Intelligence (Cognitive Services)

> In Terraform, Document Intelligence is provisioned using the generic Cognitive Account resource with `kind = "FormRecognizer"`.

1. [azurerm_cognitive_account](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cognitive_account)
2. Set `kind = "FormRecognizer"`
3. Set `sku_name = "F0"` (Free tier — includes 500 free pages/month at **₹0**). If `F0` is already used or unavailable in that region, `"S0"` is pay-per-page (**₹0** if you don't send documents to analyze).
4. `custom_subdomain_name` wasn't set in Terraform, Azure gave your resource a shared regional endpoint (`https://centralindia.api.cognitive.microsoft.com/`) and shows a "Generate Custom Domain Name" button at the top.
5. Interview Scenario
   1. **Question**: "How do you secure an Azure AI Document Intelligence endpoint so your Web App or Function App can call it without hardcoding API keys?"
      - **Answer**: Set custom_subdomain_name on azurerm_cognitive_account (required for Entra ID authentication), disable local key auth if desired (local_auth_enabled = false), and assign the Cognitive Services User RBAC role to your app's Managed Identity.
   2. **Question**: "When is custom_subdomain_name mandatory on an Azure Cognitive Services / AI resource?"
      - **Answer**: You must configure `custom_subdomain_name` (which changes the endpoint to https://<subdomain>://) whenever you want to use Microsoft Entra ID (Managed Identity / RBAC) authentication or Private Endpoints—regional endpoints only support API keys.

## 11. [Modules](https://developer.hashicorp.com/terraform/language/modules)

> A module is a collection of resources that Terraform manages together. Modularizing and sharing configurations helps you standardize how you provision infrastructure and lets you quickly and predictably provision the resources you need.

1. Every Terraform workspace includes configuration files in its root directory. Terraform refers to this configuration as the root module.
2. Modules you configure using module blocks are called child modules.
3. **Interview Tip**:Why keep the Resource Group in the root module rather than inside the Storage Account module? Because in real projects, multiple modules (Storage, VNet, Web App, Key Vault) all share the same Resource Group rather than each module creating its own separate Resource Group.

## 12. Multi-Environment Folder/ Workspace Structures

> Multi-Environment Setup using your existing SA-with-module and modules/storage_account setup.

1. Key Interview Comparison: Workspaces vs. Separate Folders/State
   1. "How do you manage multiple environments (Dev, QA, Prod) in Terraform—Workspaces or separate directories—and why?" (Expect this exact question in almost every Terraform interview:)
      1. Use CLI Workspaces when:
         - All environments share the exact same infrastructure design, the same Azure subscription/credentials, and the same remote state backend.
         - You want lightweight, temporary environments (like feature-branch testing).
      2. Use Separate Folders (environments/dev, environments/prod) when:
         - prod and dev live in different Azure subscriptions (blast-radius isolation—the #1 enterprise best practice).
         - prod needs extra resources that dev doesn't (e.g., Private Endpoints, Geo-Replication, WAF, or custom RBAC locks).
         - You want different teams/pipelines to have separate approval gates for prod state vs. dev state.
   2. Interview Upgrade (locals map): Define a locals block with a map of environment settings (e.g., dev = "LRS", prod = "GRS"), and use lookup(local.replication_map, terraform.workspace, "LRS") to pass the replication type into your module!
   3. Variable Precedence Order: In Terraform interviews, you will often be asked: "If a variable is defined in multiple places, which value wins?"
      - From lowest to highest priority:
        1. default inside variables.tf (lowest)
        2. terraform.tfvars (loaded automatically by Terraform)
        3. *.auto.tfvars (loaded automatically in alphabetical order)
        4. -var-file="prod.tfvars" on the command line
        5. -var="sa_name=..." on the command line (highest)
   4. Interview Focus: When do interviewers say not to use Terraform Workspaces? (When dev and prod require different Azure subscriptions/credentials, different backend storage accounts, or noticeably different architectures—separate folders or separate backend config files are safer).

## 13. Remote State Management

1. Interview Best Practice 
   1. (blob_properties): In production interviews, interviewers always ask "How do you protect your remote state file from accidental corruption or deletion?"
      - On azurerm_storage_account, you can add a blob_properties block with versioning_enabled = true (which lets you roll back terraform.tfstate if a bad apply corrupts it).
   2. Why `key` Is So Important for Multi-Environment & Team Setups
      1. Separating Environments Inside One Container:
         - You can store state files for multiple environments or projects inside the exact same tfstate container just by giving each one a unique key (and you can even use folder-like prefixes with /!):
           - Dev Storage: key = `"dev/storage.terraform.tfstate"`
           - Prod Storage: key = `"prod/storage.terraform.tfstate"`
           - Prod Networking: key = `"prod/vnet.terraform.tfstate"`
         - Azure Blob Storage displays `/` as virtual folders inside the `tfstate` container, keeping every environment's state cleanly isolated.
      2. Partial Backend Configuration (`-backend-config`) — Classic Interview Question:
         - Question: "If dev and prod share the same code folder, how do you change key dynamically since variables (var.*) are not allowed inside the backend block?"
           - Answer: Omit key from provider.tf and pass it at initialization time via CLI flags or separate backend config files:
             - `terraform init -backend-config="key=dev.terraform.tfstate"`
             - `terraform init -reconfigure -backend-config="key=prod.terraform.tfstate"`
      3. How State Locking Works on That Exact Blob:
         - Try running `terraform apply -var-file="dev.tfvars" -auto-approve` now, and while it is running (or by clicking the ... menu on dev.terraform.tfstate in your screenshot -> Acquire lease), observe how Azure puts a Lease lock on dev.terraform.tfstate. If someone else runs terraform plan while that lease is active, Azure blocks them until the lease is released (or unlocked via `terraform force-unlock <LOCK_ID>`).
2. How `key = "dev.terraform.tfstate"` Works
   - In the `backend "azurerm"` block, key is simply the exact file path and filename that Terraform creates inside your Azure Blob Storage container (`tfstate`) to store that environment's state file.
   - What happened when you ran terraform init:
     1. Terraform connected to your `tfstate963prafull` Storage Account and looked inside the tfstate container for a blob named `dev.terraform.tfstate`.
     2. Since it didn't exist yet, Terraform created an empty 181-byte placeholder JSON file (`dev.terraform.tfstate`) right inside that container.
     3. Notice there is no `terraform.tfstate` file on your local F: drive anymore—every time you run terraform plan, apply, or destroy, Terraform reads from and writes directly to that `dev.terraform.tfstate` blob in Azure.
