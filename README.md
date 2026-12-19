# DevOps & Azure Cloud Engineering — Hands-On Labs & Interview Prep

A structured portfolio of Infrastructure as Code (Terraform), Containerization (Docker & ACR), and CI/CD Automation (GitHub Actions with OIDC) labs and interview notes.

---

## Interview Prep Index (Mapped by Topic)

| # | Interview Topic | Markdown Guide / Folder Link | Key Interview Concepts Covered |
| :--- | :--- | :--- | :--- |
| **1** | **Terraform on Azure (Complete Guide)** | [Terraform_Azure_Notes.md](https://github.com) | Resource Groups, VNets, Storage Accounts (BFQT & `$web`), VMs, Key Vault soft-delete, Web Apps, Static Web Apps, Function Apps, PostgreSQL Flexible Server, Document Intelligence, and RBAC |
| **2** | **Terraform Multi-Environment Strategy** | [Managing-Multiple-Environments.md](https://github.com) | CLI Workspaces (`terraform.workspace` + `locals` / `lookup()`) vs. separate `.tfvars` & environment folders, plus variable precedence |
| **3** | **Terraform Remote State & Locking** | [Terraform Remote State.md](https://github.com) | `backend "azurerm"`, Azure Blob leases, `terraform force-unlock`, `state mv` / `state rm`, drift detection (`-refresh-only`), and `-backend-config` |
| **4** | **Terraform Code & Module Labs** | [Terraform/Azure/](https://github.com) | Reusable modules (`modules/`), `for_each`, `dynamic` blocks, conditionals (`? :`), functions (`merge`, `cidrsubnet`, `flatten`), and declarative `import` / `moved` blocks |
| **5** | **GitHub Actions CI/CD & OIDC** | [GitHub-Action.md](https://github.com) | Keyless Azure authentication via Entra ID OIDC Federated Credentials, Pull Request `plan`-only checks, and manual Production approval gates |
| **6** | **Live CI/CD Workflows (YAML)** | [.github/workflows/](https://github.com) | Automated Terraform `fmt`/`validate`/`plan`/`apply` workflows and Docker multi-stage image build & push pipelines |
| **7** | **Docker & Container Hardening** | [Docker/](https://github.com) | Multi-stage builds (`node` & Python `/opt/venv`), non-root `USER` hardening, `ENTRYPOINT` vs. `CMD`, Docker Compose with `.env` & persistent volumes |
| **8** | **End-to-End CI/CD + ACR Project** | [DevOps Project/ CI-CD with DGA/](https://github.com) | Automated Docker image build -> push to Azure Container Registry (`acrprafull963`) with immutable `${{ github.sha }}` tags -> deploy to Azure Web App via Managed Identity (`AcrPull`) |
| **9** | **GitHub & Git Fundamentals** | [GitHub/](https://github.com) | Branching, Pull Requests, repository management, and developer workflows |
| **10** | **AWS CI/CD Reference Notes** | [CICD- AWS.docx](https://github.com) | Multi-cloud CI/CD pipeline architecture reference |

## [GitLab](https://docs.gitlab.com/)
1. [Learn GitLab with tutorials](https://docs.gitlab.com/tutorials/)

