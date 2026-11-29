# How to Create and Use a Terraform Module (Step-by-Step Guide)

A **Terraform Module** is a reusable folder of `.tf` files that lets you create the same Azure resource (like a Storage Account, VNet, or Web App) multiple times without rewriting code.

---

## Recommended Folder Structure

Keep your reusable modules in a `modules/` folder and call them from your main (root) project folder:

```text
Terraform-Project/
├── modules/
│   └── storage_account/       <-- Child Module (Reusable Blueprint)
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── dev/                       <-- Root Module (Where you run Terraform)
    ├── providers.tf
    ├── main.tf
    ├── outputs.tf
    └── terraform.tfvars
```

---

## Step-by-Step Guide

### Step 1: Create the 3 Core Files Inside Your Module Folder
To create a module for any resource (e.g., `modules/storage_account/`), create three standard files:
* **`variables.tf`** – Defines all input settings the module accepts (like name, location, SKU).
* **`main.tf`** – Contains the actual `resource` block(s) to be created in Azure. *(Do **not** put `provider "azurerm"` inside a child module).*
* **`outputs.tf`** – Exports useful values (like resource `id` or `name`) back to the root folder.

*(Note: Keep `terraform.tfvars` in your **root** folder—like `dev/`—rather than inside the child module folder.)*

---

### Step 2: Define Input Variables in `variables.tf`
In `modules/storage_account/variables.tf`, declare a `variable` block for every setting your resource needs. Include `type`, `description`, an optional `default` value, and `validation` rules where helpful.

> **Tip:** Always check the official [Terraform AzureRM Registry Docs](https://terraform.io) to see which arguments are **Required** vs. **Optional**.

**Example (`modules/storage_account/variables.tf`):**
```hcl
variable "name" {
  type        = string
  description = "Globally unique name of the Storage Account (3-24 lowercase letters and numbers)."

  validation {
    condition     = length(var.name) >= 3 && length(var.name) <= 24 && can(regex("^[a-z0-9]+\$", var.name))
    error_message = "Storage account name must be 3 to 24 characters long and contain only lowercase letters and numbers."
  }
}

variable "resource_group_name" {
  type        = string
  description = "Name of the existing Resource Group where the Storage Account will be created."
}

variable "location" {
  type        = string
  description = "Azure region where the Storage Account will be deployed."
}

variable "account_tier" {
  type        = string
  description = "Storage tier: Standard or Premium."
  default     = "Standard"
}

variable "account_replication_type" {
  type        = string
  description = "Replication type: LRS, GRS, RAGRS, ZRS, GZRS, or RAGZRS."
  default     = "LRS"
}
```

---

### Step 3: Write the Resource Block in `main.tf`
In `modules/storage_account/main.tf`, write your Azure resource block and replace all hardcoded values with `var.<variable_name>` from Step 2.

**Example (`modules/storage_account/main.tf`):**
```hcl
resource "azurerm_storage_account" "sa" {
  name                     = var.name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.account_tier
  account_replication_type = var.account_replication_type
}
```

---

### Step 4: Expose Useful Attributes in `outputs.tf`
In `modules/storage_account/outputs.tf`, define `output` blocks for attributes other resources (or your terminal) will need after deployment—such as the resource `.id` or `.name`.

**Example (`modules/storage_account/outputs.tf`):**
```hcl
output "storage_account_name" {
  description = "The name of the created Storage Account."
  value       = azurerm_storage_account.sa.name
}

output "storage_account_id" {
  description = "The Azure Resource Manager ID of the Storage Account."
  value       = azurerm_storage_account.sa.id
}
```

---

### Step 5: Call the Module from Your Root `main.tf`
Move to your root folder (e.g., `dev/main.tf`), create your Resource Group, and call your module using a **`module` block**. Point `source` to the relative path of your module folder and pass values for all variables that don't have defaults.

**Example (`dev/main.tf`):**
```hcl
resource "azurerm_resource_group" "rg" {
  name     = "sa-test1-rg-009"
  location = "Central India"
}

module "sa" {
  source              = "../modules/storage_account"
  name                = "storageacctestmodule1"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
}
```

---

### Step 6: (Optional) Print Module Outputs in Root `outputs.tf`
A child module's `outputs.tf` only passes values up to the root module—it does **not** print them in your terminal automatically. To display them in your terminal after `terraform apply`, add an `output` block in your root folder (`dev/outputs.tf`):

```hcl
output "created_sa_id" {
  value = module.sa.storage_account_id
}
```

---

### Step 7: Initialize, Validate, and Deploy from the Root Folder
> **Important:** Always run Terraform commands inside your **root folder (`dev/`)**, never inside `modules/storage_account/`.

1. **Initialize the provider and link the local module:**
   ```bash
   terraform init
   ```
2. **Format and validate your code:**
   ```bash
   terraform fmt -recursive
   terraform validate
   ```
3. **Preview the execution plan:**
   ```bash
   terraform plan
   ```
4. **Create the resources in Azure:**
   ```bash
   terraform apply -auto-approve
   ```
5. **Clean up resources when done testing:**
   ```bash
   terraform destroy -auto-approve
   ```
