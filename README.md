# DevOps & Azure Cloud Engineering — Interview Preparation Index

A complete, hands-on portfolio of **Terraform**, **Docker & Azure Container Registry (ACR)**, **GitHub Actions CI/CD (with Keyless OIDC)**, and **Git** guides and live code labs.

---

## 1. Terraform on Azure (Infrastructure as Code)

| Interview Topic | Guide / Lab Link | Key Concepts Covered |
| :--- | :--- | :--- |
| **Terraform Azure Master Notes & Labs** | [Terraform/Azure/README.md](https://github.com) | Resource Groups, VNets, Storage Accounts (BFQT & `$web`), VMs, Key Vault soft-delete, Web Apps, Static Web Apps, Function Apps, PostgreSQL Flexible Server, Document Intelligence, NSGs, and RBAC |
| **Multi-Environment Strategy** | [Managing-Multiple-Environments.md](https://github.com) | CLI Workspaces (`terraform.workspace` + `locals` / `lookup()`) vs. separate `.tfvars` & environment folders, plus variable precedence order |
| **Remote State & State Locking** | [Terraform Remote State.md](https://github.com) | `backend "azurerm"`, Azure Blob leases, `terraform force-unlock`, `state mv` / `state rm`, drift detection (`-refresh-only`), and `-backend-config` |
| **Deploy ACR Image to Linux Web App** | [ACR-image-to-Liunx-web-app](https://github.com) | User-Assigned Managed Identity, `AcrPull` RBAC role assignment, `time_sleep` propagation buffer, and `WEBSITES_PORT` configuration |
| **AWS Terraform Labs** | [Terraform/AWS/](https://github.com) | Multi-cloud Terraform configurations on AWS |

---

## 2. Docker & Azure Container Registry (ACR)

| Interview Topic | Guide / Lab Link | Key Concepts Covered |
| :--- | :--- | :--- |
| **Docker + ACR + Terraform Integration** | [Docker-AzureACR-TF.md](https://github.com) | Building container images, keyless `az acr login`, RBAC-enabled ACR, and pulling images into Azure App Service via Managed Identity |
| **Docker Compose & Multi-Container Apps** | [Docker-Compose.md](https://github.com) | Multi-service orchestration (`web` + `redis` / `postgres`), internal DNS service discovery, `.env` injection, restart policies, and persistent named volumes |
| **Docker Security & Best Practices** | [Docker-security-best-practices.md](https://github.com) | Multi-stage builds, non-root `USER` hardening, pinned Alpine base images, `.dockerignore`, and `ENTRYPOINT` vs. `CMD` |
| **Node.js Dockerization Guide** | [Node-js-docker.md](https://github.com) | Layer caching (`package.json` + `npm ci --omit=dev`), multi-stage Express builds, and runtime container execution |
| **YAML Syntax Essentials** | [YAML-syntax.md](https://github.com) | Indentation rules, mappings vs. lists, quoting, and troubleshooting YAML errors across Docker Compose & GitHub Actions |
| **Automate Docker Push to ACR (CI)** | [docker-push-ACR-github-action.md](https://github.com) | Automated Docker Buildx pipelines pushing immutable `${{ github.sha }}` and `:latest` tags to ACR |
| **Hands-On Docker Lab Folders** | [Docker/](https://github.com) | [Docker-ACR-Demo](https://github.com) · [Docker-Multistage-Compose](https://github.com) · [Docker-Prod-Deploy](https://github.com) · [Entrypoint-Cmd-Test](https://github.com) · [Flask-Webapp-docker](https://github.com) · [Node-ACR-Demo](https://github.com) |

---

## 3. CI/CD Pipelines & GitHub Actions

| Interview Topic | Guide / Lab Link | Key Concepts Covered |
| :--- | :--- | :--- |
| **GitHub Actions CI/CD & Azure OIDC** | [GitHub-Action.md](https://github.com) | Keyless Azure authentication via Entra ID OIDC Federated Credentials, Pull Request `plan`-only validation, and manual `production` environment approval gates |
| **End-to-End CI/CD Capstone Project** | [DevOps Project/CI-CD with DGA](https://github.com) | Complete automated build -> ACR push -> Azure Web App deployment architecture |
| **Live GitHub Actions Workflows** | [.github/workflows](https://github.com) | Production YAML workflows for Terraform IaC and containerized Node.js / Python Flask deployments |
| **AWS CI/CD Architecture Notes** | [CICD- AWS.docx](https://github.com) | Multi-cloud CI/CD reference documentation |

---

## 4. Git & GitHub Fundamentals

| Interview Topic | Guide / Lab Link | Key Concepts Covered |
| :--- | :--- | :--- |
| **Git & GitHub Overview** | [GitHub/Readme.md](https://github.com) | Repository workflows, branching, and collaboration fundamentals |
| **Git DevOps Cheat Sheet** | [git_devops_cheatsheet.md](https://github.com) | Essential daily Git commands for DevOps engineers |

## 5. [GitLab](https://docs.gitlab.com/)
1. [Learn GitLab with tutorials](https://docs.gitlab.com/tutorials/)

