# Managing Multiple Environments in Terraform (Workspaces vs. `.tfvars` & Folders)

When deploying infrastructure for **Dev**, **QA**, and **Prod**, you should never duplicate your entire Terraform code. Instead, reuse the same **Module** and separate your environment values and state files using one of two standard approaches:

1. **Approach 1:** Terraform CLI Workspaces (`terraform workspace`)
2. **Approach 2:** `.tfvars` Files & Separate Environment Folders

---

## Approach 1: Terraform CLI Workspaces

With **Workspaces**, you keep **one single code folder** and switch between isolated state files (`terraform.tfstate.d/<workspace>/terraform.tfstate`) using CLI commands. Terraform provides the built-in variable **`terraform.workspace`** so your code knows which environment is active.

### Step 1: Create and Switch Workspaces
Run these commands in your root project folder:

```bash
# Check existing workspaces (starts on 'default')
terraform workspace list

# Create new workspaces for dev and prod
terraform workspace new dev
terraform workspace new prod

# Switch between workspaces anytime
terraform workspace select dev
```

### Step 2: Use `locals`, `lookup()`, and `terraform.workspace` in `main.tf`
Use a `locals` map (like a lookup table) to automatically pick different settings based on the active workspace:

```hcl
locals {
  account_tier_map = {
    dev  = "Standard"
    prod = "Standard"
  }

  replication_map = {
    dev  = "LRS" # Cheaper for Dev
    prod = "GRS" # Geo-redundant for Prod
  }
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-storage-${terraform.workspace}"
  location = "Central India"
}

module "sa" {
  source                   = "../modules/storage_account"
  name                     = "satest963${terraform.workspace}"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = lookup(local.account_tier_map, terraform.workspace, "Standard")
  account_replication_type = lookup(local.replication_map, terraform.workspace, "LRS")
}
```

### Step 3: Plan & Apply per Workspace
```bash
# Deploy Dev
terraform workspace select dev
terraform plan
terraform apply -auto-approve

# Preview Prod without deploying
terraform workspace select prod
terraform plan
```

---

## Approach 2: `.tfvars` Files & Environment Folder Structure

With **`.tfvars` files**, you remove workspace logic from `main.tf` and store each environment's values in a plain `key = "value"` text file.

### Recommended Enterprise Folder Structure
In real-world projects, each environment gets its own folder so `dev` and `prod` never accidentally share or overwrite the same state file:

```text
Terraform-Project/
├── modules/
│   └── storage_account/         <-- Shared Reusable Module
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── environments/
    ├── dev/                     <-- Isolated Dev Folder & State
    │   ├── provider.tf
    │   ├── main.tf
    │   ├── variables.tf
    │   └── dev.tfvars
    └── prod/                    <-- Isolated Prod Folder & State
        ├── provider.tf
        ├── main.tf
        ├── variables.tf
        └── prod.tfvars
```

### Step 1: Declare Input Variables in `variables.tf`
```hcl
variable "rg_name" {
  description = "Name of the Resource Group"
  type        = string
}

variable "sa_name" {
  description = "Name of the Storage Account"
  type        = string
}

variable "account_tier" {
  description = "Storage tier (Standard or Premium)"
  type        = string
  default     = "Standard"
}

variable "account_replication_type" {
  description = "Replication type (LRS, GRS, ZRS, etc.)"
  type        = string
  default     = "LRS"
}
```

### Step 2: Reference `var.*` in `main.tf`
```hcl
resource "azurerm_resource_group" "rg" {
  name     = var.rg_name
  location = "Central India"
}

module "sa" {
  source                   = "../modules/storage_account"
  name                     = var.sa_name
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = var.account_tier
  account_replication_type = var.account_replication_type
}
```

### Step 3: Create `dev.tfvars` and `prod.tfvars`

**`dev.tfvars`:**
```hcl
rg_name                  = "rg-storage-dev"
sa_name                  = "satest963dev"
account_tier             = "Standard"
account_replication_type = "LRS"
```

**`prod.tfvars`:**
```hcl
rg_name                  = "rg-storage-prod"
sa_name                  = "satest963prod"
account_tier             = "Standard"
account_replication_type = "GRS"
```

### Step 4: Run Terraform with `-var-file`
```bash
# Preview or apply Dev settings
terraform plan -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars" -auto-approve

# Preview or apply Prod settings
terraform plan -var-file="prod.tfvars"
```

---

## Interview Quick Comparison: When to Use Which?

| Feature | CLI Workspaces (`terraform workspace`) | Separate Folders + `.tfvars` |
| :--- | :--- | :--- |
| **Best Used For** | Temporary testing, feature branches, or identical environments in the same subscription. | Production enterprise setups with strict isolation between Dev, QA, and Prod. |
| **State Isolation** | Stored under one backend (`terraform.tfstate.d/`). | Completely separate state files and backends per environment. |
| **Different Azure Subscriptions?** | Hard to manage cleanly. | Easy—each folder can target its own subscription and credentials. |
| **Risk of Human Error** | Higher (forgetting which workspace you selected before running `apply`/`destroy`). | Lower (you explicitly `cd` into `dev/` or `prod/`). |

### Variable Precedence (Lowest to Highest Priority)
If a variable is set in multiple places, Terraform applies this order:
1. `default` in `variables.tf` *(lowest)*
2. `terraform.tfvars` (loaded automatically)
3. `*.auto.tfvars` (loaded automatically)
4. `-var-file="prod.tfvars"` (CLI flag)
5. `-var="sa_name=..."` (CLI flag — *highest*)
