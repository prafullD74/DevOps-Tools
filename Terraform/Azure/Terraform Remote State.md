# Terraform Remote State (`azurerm` Backend) & State Management Guide

Storing your `terraform.tfstate` file remotely in **Azure Blob Storage** instead of on a local computer protects sensitive secrets, enables team collaboration, and prevents simultaneous changes using **State Locking**.

---

## Section 1: Configuring Remote State (`backend "azurerm"`)

### Step 1: Bootstrap the Azure Storage Account & Container
Before configuring the backend, create a dedicated Resource Group, Storage Account, and private Container in Azure (via a separate `bootstrap/` folder or Azure CLI) to hold your state files:

* **Resource Group:** `rg-tfstate-india`
* **Storage Account:** `tfstate963prafull` (`Standard_LRS`, with **Blob Versioning** enabled for state recovery)
* **Container:** `tfstate` (Private access)

### Step 2: Add the `backend "azurerm"` Block in Root `provider.tf`
Inside your main project's `terraform { ... }` block (right below `required_providers`), add the `backend "azurerm"` configuration:

```hcl
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-tfstate-india"
    storage_account_name = "tfstate963prafull"
    container_name       = "tfstate"
    key                  = "dev.terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
  subscription_id = "f3075d49-4d09-4aee-89fc-e0947e22bc03"
}
```

> **Important Rules for `backend` Blocks:**
> * **`key`** defines the exact blob path and filename created inside the `tfstate` container (e.g., `dev.terraform.tfstate` or `prod/storage.terraform.tfstate`).
> * **No Variables Allowed:** You cannot use `var.*` or `local.*` inside a `backend` block because Terraform initializes the backend *before* loading variables.

### Step 3: Initialize & Migrate State
Run `terraform init` to connect to Azure Blob Storage (use `-migrate-state` if migrating an existing local state file):

```bash
terraform init
# Or if moving an existing local terraform.tfstate to Azure:
terraform init -migrate-state
```

### Step 4: Clean Up in Reverse Order (Important!)
When destroying infrastructure that uses a remote backend, **always destroy in reverse order**:
1. Destroy your **application/project resources first** (`SA-with-module`) while the state Storage Account still exists.
2. Destroy the **bootstrap state Storage Account second** (`rg-tfstate-india`).

---

## Section 2: Hands-On State Testing Commands

Run these commands inside your project directory to inspect, refresh, modify, and troubleshoot your remote state file:

### 1. Inspecting State (Read-Only)
```bash
# List all resources currently tracked in the state file
terraform state list

# Show every live attribute and property of a specific resource (use quotes in PowerShell)
terraform state show "module.sa.azurerm_storage_account.sa"

# Download and view the raw JSON state file from Azure Blob Storage
terraform state pull
```

### 2. Detecting Manual Changes / Drift (`-refresh-only`)
```bash
# Safely check if anyone made manual changes in the Azure Portal without modifying infrastructure
terraform plan -refresh-only -var-file="dev.tfvars"

# Update the state file to accept the manual changes detected above
terraform apply -refresh-only -var-file="dev.tfvars"
```

### 3. Moving or Removing Resources in State (Without Destroying in Azure)
```bash
# Rename or move a resource into a module inside state without recreating it in Azure
terraform state mv "azurerm_storage_account.sa" "module.sa.azurerm_storage_account.sa"

# Stop Terraform from tracking a resource without deleting it from Azure
terraform state rm "module.sa.azurerm_storage_account.sa"
```

### 4. Importing Existing Azure Resources into State | [Import-block](.//Import-block) | [import block reference](https://developer.hashicorp.com/terraform/language/block/import) | [Import resources overview](https://developer.hashicorp.com/terraform/language/import)

```bash
# Attach a manually created Azure resource to a matching resource block in your .tf file
terraform import "azurerm_resource_group.rg" "/subscriptions/<sub-id>/resourceGroups/<rg-name>"
```

### 5. Releasing a Stuck State Lock
```bash
# Manually unlock a state file if a previous Terraform run crashed mid-execution
terraform force-unlock <LOCK_ID>
```

---

## Section 3: Interview Questions & Answers (Remote State & State Surgery)

### Q1: How does State Locking work in Azure Blob Storage?
**Answer:** Azure Blob Storage natively supports **Blob Leases**. Whenever a user or CI/CD pipeline runs `terraform plan` or `terraform apply`, Terraform automatically acquires an exclusive lease on the `.tfstate` blob (`Lease State: Leased`). If another user runs Terraform at the same time, Azure blocks the request with an `Error acquiring the state lock: state blob is already locked` message until the first operation finishes and releases the lease.

### Q2: What happens if a CI/CD pipeline crashes mid-apply and leaves the state file locked?
**Answer:** If the lock is not released automatically after a crash, you retrieve the `Lock ID` from the error output and run **`terraform force-unlock <LOCK_ID>`** (or break the lease manually on the blob in the Azure Portal if an admin acquired a manual lease with no `terraformlockid` metadata).

### Q3: Why should you never edit `terraform.tfstate` manually, and how do you protect it in Azure?
**Answer:** Manual edits can corrupt the JSON schema, break dependency mappings, or cause accidental resource deletion. To protect remote state in Azure:
1. Enable **Blob Versioning** and **Soft Delete** on the state Storage Account so you can roll back to a previous state version if corruption occurs.
2. Restrict access using **RBAC (`Storage Blob Data Contributor`)** and disable public access.

### Q4: You refactored an existing resource into a child module, and now `terraform plan` wants to destroy and recreate it. How do you fix this with zero downtime?
**Answer:** When a resource moves into a module, its address changes (e.g., from `azurerm_storage_account.sa` to `module.sa.azurerm_storage_account.sa`). Run **`terraform state mv`** to update the address inside the state file so Terraform recognizes it as the exact same Azure resource without destroying it.

### Q5: What is the difference between `terraform refresh` and `terraform plan -refresh-only`?
**Answer:** `terraform refresh` is deprecated because it immediately overwrites your state file without showing you what changed first. **`terraform plan -refresh-only`** safely previews any manual changes ("configuration drift") made outside Terraform in the Azure Portal before you decide whether to update state with `terraform apply -refresh-only`.

### Q6: Since variables (`var.*`) are not allowed inside a `backend` block, how do you use different state keys for `dev` and `prod` from the same code?
**Answer:** Use **Partial Backend Configuration**—leave `key` out of the `backend "azurerm"` block in `provider.tf` and pass it dynamically during initialization:
```bash
terraform init -backend-config="key=dev.terraform.tfstate"
terraform init -reconfigure -backend-config="key=prod.terraform.tfstate"
```
