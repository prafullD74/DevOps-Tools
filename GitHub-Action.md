# GitHub Actions CI/CD for Terraform using OpenID Connect (OIDC)

## 1. GitHub Actions + Terraform

### Step 1: Keyless Azure Authentication via OIDC (Zero Secrets Stored!)

1. Official Doc: [Authenticate to Azure from GitHub Actions using OIDC](https://learn.microsoft.com/en-us/azure/developer/github/connect-from-azure-openid-connect)
   1. Microsoft Entra ID -> App registrations, create a dedicated `github-actions-terraform` app and assign it `Contributor` on your subscription.
      - Create an application [`az ad app create`](https://learn.microsoft.com/en-us/cli/azure/ad/app?view=azure-cli-latest#az-ad-app-create-examples)

        ```powershell
        az login 
        ```

        - Or use [`az login --use-device-code`](https://learn.microsoft.com/en-us/cli/azure/authenticate-azure-cli-interactively?view=azure-cli-latest)
        - Get a list of subscriptions for the logged in account. [`az account list -o table`](https://learn.microsoft.com/en-us/cli/azure/account?view=azure-cli-latest#az-account-list)
        - Set a subscription [`az account set -n mysubscription`](https://learn.microsoft.com/en-us/cli/azure/account?view=azure-cli-latest#az-account-set) 

        ```powershell
        az ad app create --display-name github-actions-terraform
        ```

      - Assign [Azure built-in roles](https://learn.microsoft.com/en-in/azure/role-based-access-control/built-in-roles) `Contributor` role on your subscription
        1. Step 1: create the service principal [az ad sp create](https://learn.microsoft.com/en-us/cli/azure/ad/sp?view=azure-cli-latest#az-ad-sp-create)

            ```powershell
            az ad sp create --id <Application ID>
            ```

        2. Step 2: confirm it exists

            ```powershell
            az ad sp show --id <Application ID> --query "{name:displayName, appId:appId, objectId:id}" -o json
            ```

        3. Step 3: assign the role [az role assignment create](https://learn.microsoft.com/en-us/cli/azure/role/assignment?view=azure-cli-latest#az-role-assignment-create)

            ```powershell
            az role assignment create --assignee <Application ID> --role "Contributor" --scope /subscriptions/f3075d49-4d09-4aee-89fc-e0947e22bc03
            ```

        4. Step 4: verify

            ```powershell
            az role assignment list --assignee 45a7ab92-2949-4d85-a7a4-a51485959a92 --all -o table
            ```

   2. Inside that App Registration, go to **Certificates & secrets -> Federated credentials -> + Add credential**, choose `GitHub Actions deploying Azure resources`, and enter your GitHub username `<username>`, repository (DevOps-Tools), and entity type (Branch -> main, plus a second credential for Pull request if you want PR plans).
      1. Get both **Organization ID** and **Repository ID** from GitHub's public API, with no login needed.
         1. Organization ID (your account's numeric ID)

            ```powershell
            (Invoke-RestMethod https://api.github.com/users/prafullD74).id
            ```

         2. Repository ID

            ```powershell
            (Invoke-RestMethod https://api.github.com/repos/prafullD74/DevOps-Tools).id
            ```

      2. Fill Out Each Field on the Azure Portal Screen
         - Issuer: Leave as `https://token.actions.githubusercontent.com`
         - Organization: `prafullD74`
         - Organization ID: Paste the numeric ID returned by the first PowerShell command above
         - Repository: `DevOps-Tools`
         - Repository ID: Paste the numeric ID returned by the second PowerShell command above
         - Entity type: Select *Branch* -> then enter *main* in the GitHub branch name box that appears below it
         - Name (under Credential details): Give it a descriptive name like github-main-branch and click Add
   3. Add the 3 IDs to Your GitHub Repository Secrets
      1. Go to your App Registration's Overview page in Azure and copy: **Application (client) ID** and **Directory (tenant) ID**
      2. Open your GitHub repo (prafullD74/DevOps-Tools) -> Settings -> Secrets and variables -> Actions -> Click `New repository secret`, and `Add secret`:
         - `AZURE_CLIENT_ID` | `AZURE_TENANT_ID` | `AZURE_SUBSCRIPTION_ID`
   4. [OpenID Connect (OIDC) defined](https://www.microsoft.com/en-in/security/business/security-101/what-is-openid-connect-oidc)
   5. Interview Question to Master: "Why do modern CI/CD pipelines use OIDC Federated Credentials instead of storing AZURE_CLIENT_SECRET in GitHub Secrets?"
      - **Answer**: Secrets/passwords can leak and expire (causing sudden pipeline outages), whereas OIDC exchanges a short-lived cryptographic token per workflow run directly between GitHub and Entra ID with zero stored passwords.

### Step 2: Bootstrap Remote State Storage for the Pipeline

1. **Why This Matters*: GitHub Actions spins up a brand-new, empty virtual runner on every job—if you don't use your backend "azurerm" remote state in Azure Blob Storage, GitHub Actions will forget what it created on the previous run!
2. Create a small Resource Group + Storage Account (Standard_LRS) + `tfstate` container in Azure.
   1. Create a new resource group. [az group create](https://learn.microsoft.com/en-us/cli/azure/group?view=azure-cli-latest#az-group-create)

   ```powershell
   az group create -l centralindia -n Remote-State-Storage-Github-Action
   ```

   2. Create a storage account. [az storage account create](https://learn.microsoft.com/en-us/cli/azure/storage/account?view=azure-cli-latest#az-storage-account-create)

   ```powershell
   az storage account create -n githubpipelinewithtf -g Remote-State-Storage-Github-Action
   ```

   3. List storage accounts. [az storage account list](https://learn.microsoft.com/en-us/cli/azure/storage/account?view=azure-cli-latest#az-storage-account-list)

   ```powershell
   az storage account list -g Remote-State-Storage-Github-Action --query "[].{Name:name, Location:location, Kind:kind, Tier:accessTier, State:provisioningState}" -o table
   ```

   4. Create a container in a storage account.[az storage container create](https://learn.microsoft.com/en-us/cli/azure/storage/container?view=azure-cli-latest#az-storage-container-create)

   ```powershell
   az storage container create -n tfstate --account-name githubpipelinewithtf
   ```

3. Make sure your `github-actions-terraform` App Registration has `Contributor` (and Storage Blob Data Contributor if using use_azuread_auth = true for remote state) assigned on your subscription!
   - Check Default access

     ```powershell
     az role assignment list --scope /subscriptions/f3075d49-4d09-4aee-89fc-e0947e22bc03/resourcegroups/Remote-State-Storage-Github-Action/providers/Microsoft.Storage/storageAccounts/githubpipelinewithtf --include-inherited -o table
     ```

   - Storage account level

     ```powershell
     az role assignment list --scope /subscriptions/f3075d49-4d09-4aee-89fc-e0947e22bc03/resourceGroups/Remote-State-Storage-Github-Action/providers/Microsoft.Storage/storageAccounts/githubpipelinewithtf --include-inherited --query "[].{Role:roleDefinitionName, Principal:principalName, Type:principalType, Scope:scope}" -o table
     ```

   - Container level (`tfstate`)

     ```powershell
     az role assignment list --scope /subscriptions/f3075d49-4d09-4aee-89fc-e0947e22bc03/resourceGroups/Remote-State-Storage-Github-Action/providers/Microsoft.Storage/storageAccounts/githubpipelinewithtf/blobServices/default/containers/tfstate --include-inherited --query "[].{Role:roleDefinitionName, Principal:principalName, Type:principalType, Scope:scope}" -o table
     ```

   - Check one specific identity (your pipeline's app)

     ```powershell
     az role assignment list --assignee 45a7ab92-2949-4d85-a7a4-a51485959a92 --all --query "[].{Role:roleDefinitionName, Scope:scope}" -o table
     ```

   - Grant it on the container (least privilege)

     ```powershell
     az role assignment create --assignee 45a7ab92-2949-4d85-a7a4-a51485959a92 --role "Storage Blob Data Contributor" --scope /subscriptions/f3075d49-4d09-4aee-89fc-e0947e22bc03/resourceGroups/Remote-State-Storage-Github-Action/providers/Microsoft.Storage/storageAccounts/githubpipelinewithtf/blobServices/default/containers/tfstate
     ```

   - For Terraform's azurerm backend using Entra ID auth (use_azuread_auth = true or ARM_USE_AZUREAD=true), the identity needs a data-plane role

### Step 3: Build Your Workflow File (.github/workflows/terraform.yml)

1. Official Docs: [GitHub Actions Workflow Syntax](https://docs.github.com/en/actions/using-workflows/workflow-syntax-for-github-actions) | HashiCorp [`setup-terraform`](https://github.com/hashicorp/setup-terraform) Action | Azure [`login`](https://github.com/marketplace/actions/azure-login) Action
2. [Automate Terraform with GitHub Actions](https://developer.hashicorp.com/terraform/tutorials/automation/github-actions)
3. Create Your Demo Terraform Folder in the Repo (Terraform/Azure/GitHub-Actions-Demo/):
4. Create .github/workflows/terraform.yml at the Root of DevOps-Tools

### Step 4: Add Production Approval Gates (GitHub Environments)

1. **Interview Scenario**: "How do you prevent a bad Terraform change from automatically deploying to Production without human approval?"
   - **How to Test**: In GitHub (**Settings -> Environments**), create a `production environment`, enable **Required reviewers** (add yourself), and reference `environment: production` on your `apply` job—GitHub Actions will pause after `plan` and wait for you to click **Approve and deploy!**

### Step 5: Built a production-grade CI/CD flow that directly answers three major DevOps interview questions:

1. Keyless Cloud Auth: OIDC Federated Credentials (`azure/login@v2`) with zero stored client secrets.
2. Automated Quality Gates: `terraform fmt -check` -> `init` -> `validate` -> `plan` -> `apply` triggered automatically on Git push.
3. Stateless Runner Persistence: Remote state stored in Azure Blob Storage (`githubpipelinewithtf`) so ephemeral GitHub runners track infrastructure cleanly across runs.

---

## 2. Step Plan to Add PR Plans + Manual Approval Gates

### Step 1: Add OIDC Federated Credentials in Entra ID for Pull Requests & Environments

> Right now, your Entra ID App Registration only trusts tokens coming from branch: main. When a Pull Request runs—or when a job uses a GitHub environment—GitHub sends a different OIDC Subject claim, so Entra ID will reject the login unless you register them first:

1. Open your App Registration in **Microsoft Entra ID -> Certificates & secrets -> Federated credentials -> + Add credential.**
2. Credential #2 (For Pull Requests):
   - Entity type: Select `Pull request` (or click Edit (optional) on Subject identifier and set it to `repo:prafullD74/DevOps-Tools:pull_request`).
   - Name: `github-pull-request` -> click Add.
3. Credential #3 (For the `production` Environment Approval Gate):
   - Entity type: Select Environment -> enter production as the Environment name (Subject identifier becomes `repo:prafullD74/DevOps-Tools:environment:production`).
   - Name: `github-prod-env` -> click Add.

### Step 2: Create a Protected production Environment in GitHub

1. Open your `DevOps-Tools` repository on GitHub -> go to Settings -> Environments (in the left sidebar).
2. Click **New environment**, name it `production` (exact lowercase match to the credential above), and click **Configure environment**.
3. Check the box for **Required reviewers**, search for and select your GitHub username (`prafullD74`), and click **Save protection rules**.

### Step 3: Split .github/workflows/terraform.yml into Two Jobs (plan -> apply)

> In your current workflow, plan and apply run inside one single job. To add a manual approval pause between plan and apply, split them into two separate jobs:

1. Job 1 (`terraform-plan`):
   - Runs on both pull_request and push to main.
   - Executes `checkout` -> `azure/login@v2` -> `setup-terraform` -> `fmt -check` -> `init` -> `validate` -> `plan`.
2. Job 2 (`terraform-apply`):
   - Add `needs: terraform-plan` (waits until the plan job succeeds).
     - Use `needs: terraform1` (GitHub Actions strictly validates workflow schema keys, plural `needs`, and links jobs by their YAML key ID  `terraform1`)
   - Add `if: github.ref == 'refs/heads/main' && github.event_name == 'push'` (skips apply completely during Pull Requests!).
   - Add `environment: production` (triggers GitHub's manual reviewer pause before running `azure/login@v2` and `terraform apply -auto-approve`).
   - Must repeat `actions/checkout@v4`, `azure/login@v2`, `hashicorp/setup-terraform@v3`, and `terraform init` before `Terraform Apply` inside **terraform2**.
     - Why it's necessary
       - In GitHub Actions, every job (`terraform1` and `terraform2`) runs on a completely separate, brand-new virtual machine (`ubuntu-latest`).
       - When `terraform1` finishes, its runner VM is destroyed. When `terraform2` starts after your manual approval, its **new runner VM has no repository files, no Azure login session, no Terraform binary, and no .terraform provider plugins** unless you initialize them again!

### Step 4: How to Test the Full Prodction test Workflow in Your Browser

1. Update `.github/workflows/terraform.yml` and commit it to main.
2. Open `Terraform/Azure/GitHub-Actions-Demo/main.tf` on GitHub -> click Edit -> add a `tags = { Environment = "Production" }` block -> at the bottom, choose `"Create a new branch for this commit and start a pull request"` -> click **Propose changes** -> **Create pull request**.

   ```hcl
   resource "azurerm_resource_group" "rg" {
   name     = "github-workflow-test"
   location = "centralindia"

   tags = {
      Environment = "Production"
   }
   }
   ```

3. Watch the PR check: GitHub Actions runs only `terraform-plan`, shows the `+ tags` change in the plan output, and skips `terraform-apply`.
4. Merge the PR into `main`: Watch `terraform-plan finish`, and then see `terraform-apply` pause in yellow ("Waiting for review") until you click **Review deployments -> Approve and deploy!**

## GitHub Workflow Example

```yaml
name: Terraform Azure CI/CD

on:
  push:
    branches:
      - main
    paths:
      - 'Terraform/Azure/GitHub-Actions-Demo/**'
      - '.github/workflows/terraform.yml'
  pull_request:
    branches:
      - main
    paths:
      - 'Terraform/Azure/GitHub-Actions-Demo/**'

# Required so GitHub can request an OIDC token from Entra ID
permissions:
  id-token: write
  contents: read

# Ensures all Terraform commands run inside your demo folder
defaults:
  run:
    working-directory: Terraform/Azure/GitHub-Actions-Demo

jobs:
  terraform:
    name: Terraform Plan & Apply
    runs-on: ubuntu-latest

    steps:
      - name: Checkout Repository
        uses: actions/checkout@v4

      - name: Azure Login via OIDC
        uses: azure/login@v2
        with:
          client-id: ${{ secrets.AZURE_CLIENT_ID }}
          tenant-id: ${{ secrets.AZURE_TENANT_ID }}
          subscription-id: ${{ secrets.AZURE_SUBSCRIPTION_ID }}

      - name: Setup Terraform
        uses: hashicorp/setup-terraform@v3

      - name: Terraform Format Check
        run: terraform fmt -check

      - name: Terraform Init
        run: terraform init

      - name: Terraform Validate
        run: terraform validate

      - name: Terraform Plan
        run: terraform plan -no-color

      - name: Terraform Apply
        if: github.ref == 'refs/heads/main' && github.event_name == 'push'
        run: terraform apply -auto-approve
```