# Docker & Azure Container Registry (ACR)

- [1. Docker + ACR + Terraform](#1-docker--acr--terraform)
- [2. Azure Container Registry](#2-azure-container-registry)
- [3. Interview Questions to Master:](#3-interview-questions-to-master)
- [4. Repo: Docker-ACR-Demo](./Docker-ACR-Demo/)

## 1. Docker + ACR + Terraform

### Step 1: Build & Test a Local Docker Image

1. Official Doc: [Dockerfile Reference](https://docs.docker.com/reference/dockerfile/)
2. Make sure Docker Desktop is running on your Windows machine (`docker --version` and `docker ps` in PowerShell).
3. Create a practice folder `Docker-ACR-Demo` with two files:
   1. `index.html`: A simple line of HTML text (e.g., `<h1>Hello from Azure Container Registry!</h1>`).
   2. `Dockerfile`: Use FROM `nginx:alpine` and `COPY index.html /usr/share/nginx/html/index.html`.
4. Build and test it locally in PowerShell:
   - `docker build -t myapp:v1 .`
     - `-t` names the [built image](https://docs.docker.com/reference/cli/docker/image/build/) in `name:tag` format. If you omit the tag, Docker uses `latest`. You can specify `-t` more than once to apply multiple tags.
   - `docker run -d -p 8080:80 --name test-web myapp:v1`
   - Open `http://localhost:8080` in your browser to verify it works.
   - Clean up (`docker stop test-web and docker rm test-web`). or `docker rm -f test-web`

### Step 2: Provision Azure Container Registry (ACR) via Terraform

1. Official Doc: [azurerm_container_registry](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_registry)

### Step 3: Push Your Docker Image to ACR

1. Official Doc: [Push and pull images in Azure Container Registry](https://learn.microsoft.com/en-us/azure/container-registry/container-registry-get-started-docker-cli)
2. Log Docker into your ACR via Azure CLI (uses your Entra ID identity—no admin password needed!):

    ```powershell
    az acr login --name acrprafull963
    ```

3. Tag your local image with your ACR's login_server (acrprafull963.azurecr.io):

    ```powershell
    docker tag myapp:v1 acrprafull963.azurecr.io/myapp:v1
    ```

4. Push the image to Azure:

```powershell
docker push acrprafull963.azurecr.io/myapp:v1
```

5. Verify in the Azure Portal under ACR -> Services -> Repositories that myapp (v1) appears! OR Run below command.
   1. Log in to an Azure Container Registry: [az acr login -n myregistry](https://learn.microsoft.com/en-us/cli/azure/acr?view=azure-cli-latest#az-acr-login) use `--expose-token` if Docker is not install.

      ```powershell
      az acr login -n acrprafull963
      ```

   2. Tag the image by using the `docker tag` command with your registry's login server, tag the `myapp` image with `v1`. Run `az acr list -o table` to get the `Login server` value.

      ```powershell
      docker tag myapp:v1 acrprafull963.azurecr.io/myapp:v1
      ```

   3. Use `docker push` to push the image to the registry instance. `docker push <login-server>/hello-world:v1` Replace `<login-server>` with the login server name of your registry instance.

      ```powershell
      docker push acrprafull963.azurecr.io/myapp:v1
      ```

   4. Go to the Container Registry then form left pan select services and Repositories confirm myapp (v1) is stored there! OR use [az acr repository list](https://learn.microsoft.com/en-us/cli/azure/acr/repository?view=azure-cli-latest#az-acr-repository-list) List repositories in an Azure Container Registry.
      1. List tags in a repository `az acr repository show-tags -n acrprafull963 --repository <repo-name> -o table`
      2. Show details for one image `az acr repository show -n acrprafull963 --image <repo-name>:<tag> -o json`
      3. To delete `az acr delete -n acrprafull963`

      ```powershell
      az acr repository list -n acrprafull963 -o table
      ```

### Step 4: Deploying your ACR Container to an Azure Linux Web App (F1 Free tier) via Terraform using Managed Identity (`AcrPull`).

1. [Data Source: azurerm_container_registry](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/container_registry)
2. Repo [ACR-image-to-Liunx-web-app](../Terraform/Azure/ACR-image-to-Liunx-web-app)
3. [Configure a custom container for Azure App Service](https://learn.microsoft.com/en-us/azure/app-service/configure-custom-container?pivots=container-linux)
4. [container_registry_use_managed_identity = true](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/linux_web_app#container_registry_use_managed_identity-1)
   - Put `container_registry_use_managed_identity = true` right next to `always_on = false` inside `site_config { ... }`. Without this setting, Azure App Service tries to pull from ACR anonymously (or looks for `DOCKER_REGISTRY_SERVER_USERNAME` / `PASSWORD` in `app_settings`) instead of using its Managed Identity.
5. [Use a managed identity to authenticate to an Azure container registry](https://learn.microsoft.com/en-us/azure/container-registry/container-registry-authentication-managed-identity?tabs=azure-cli)
6. Error: **`ACRTokenRetrievalFailure: Fetching Acr token failed -- response status indicates failure. Status Code: Unauthorized `**
   - Means App Service tried to authenticate with ACR using Managed Identity, and ACR rejected it (either because the role assignment hasn't finished propagating yet, or because `AcrPull` is also required alongside `Container Registry Repository Reader`).
   - (Interview Tip: Expect this exact scenario in interviews! When a Web App or AKS cluster fails its initial image pull with `ACRTokenRetrievalFailure` / `Unauthorized`, it is almost always a **race condition** where the app started before `azurerm_role_assignment` finished propagating—solved in Terraform by adding `depends_on` or a `time_sleep` resource between the role assignment and the container startup.)
   - To solve the circular dependency (since a System-Assigned Managed Identity isn't created until the Web App exists, meaning the role assignment normally has to happen after the Web App), use a User-Assigned Managed Identity (`azurerm_user_assigned_identity`) instead.
   - Inside `site_config`, keep `container_registry_use_managed_identity = true` and add `container_registry_managed_identity_client_id = azurerm_user_assigned_identity.<name>.client_id` (required whenever using a User-Assigned identity instead of System-Assigned!). (Why it's necessary: A Web App can have multiple User-Assigned identities attached, so without `container_registry_managed_identity_client_id`, App Service still tries to look for a System-Assigned identity and throws `Unauthorized!`)
   - Add `depends_on = [azurerm_role_assignment.<name>]` on `azurerm_linux_web_app` so Terraform finishes granting ACR access before creating or starting the Web App.
   - To make Terraform pause 30 seconds after granting `AcrPull` and before creating the Web App, chain the resources in this exact order:
     - Inside `required_providers { ... }`, add `time = { source = "hashicorp/time", version = "~> 0.12.0" }`
     - Add `resource "time_sleep" "wait_for_rbac"` and Set `create_duration = "30s"`  with `Set depends_on = [azurerm_role_assignment.acrpull]` inside `time_sleep` so the timer only starts after Azure confirms the role assignment is created.
     - Point `azurerm_linux_web_app.lnxweb's` `depends_on` to `time_sleep.wait_for_rbac`
7. **Zero-Secret Container Pulls**: Disabled ACR admin keys (`admin_enabled = false`) and authenticated via a User-Assigned Managed Identity (`container_registry_use_managed_identity = true` + `container_registry_managed_identity_client_id`).
8. **Eliminated RBAC Race Conditions**: Used `azurerm_role_assignment` (`AcrPull`) + `time_sleep (30s)` + `depends_on` so App Service waited until Entra ID permissions finished propagating before pulling `myapp:v1`.

## 2. [(Azure Container Registry)](https://learn.microsoft.com/en-in/azure/container-registry/container-registry-intro)

1. If you create a registry with the `Tenant Reuse` DNL scope [(Domain Name Label (DNL) protected registries)](https://learn.microsoft.com/en-in/azure/container-registry/container-registry-get-started-portal#configure-domain-name-label-dnl-option), the login server might look like `mycontainerregistry-abc123.azurecr.io` with a **hash in the DNS name**. If you create a registry with the `Unsecure` DNL option, the login server looks like` mycontainerregistry.azurecr.io`, **without the hash**.
2. [Quickstart: Build and run a container image using Azure Container Registry Tasks](https://learn.microsoft.com/en-in/azure/container-registry/container-registry-quickstart-task-cli)
3. [Tutorial: Build and deploy container images in the cloud with Azure Container Registry Tasks](https://learn.microsoft.com/en-in/azure/container-registry/container-registry-tutorial-quick-task)
4. [Quickstart: Create a private container registry using Azure PowerShell](https://learn.microsoft.com/en-in/azure/container-registry/container-registry-get-started-powershell)

## 3. Interview Questions to Master:

- **Q1:** Difference between an Image and a Container? 
  - **Ans:** Image = read-only template/blueprint; Container = live running instance of that image.
- **Q2:** Difference between `COPY` and `ADD` in a Dockerfile? 
  - **Ans:** `COPY` simply copies local files; `ADD` also auto-extracts `.tar` archives and fetches remote URLs —interviewers prefer `COPY` for predictability and security.
- **Q3:** Why use `nginx:alpine` instead of `ubuntu`? 
  - **Ans:** Smaller image size = faster CI/CD pulls and smaller security attack surface.
- **Q4:** Why should you never use `:latest` or unpinned tags like `:alpine` in a Dockerfile?
  - **Ans:** Because unpinned tags are mutable and can silently pull breaking changes or unpatched OS packages. Pinning a specific patch version (e.g., `nginx:1.27-alpine` or `nginx:1.27.4-alpine-slim`) ensures reproducible builds.
  - **Container Image Scanning in CI/CD**: That warning is Docker Scout scanning the base OS packages for known CVEs (`1 Critical, 8 High`). In real pipelines (like GitHub Actions or Microsoft Defender for Containers on ACR), teams run vulnerability scanners (`trivy` or `docker scout`) before pushing images to ACR and block builds with Critical CVEs [(Common Vulnerabilities and Exposures)](https://www.redhat.com/en/topics/security/what-is-cve). 
    - A **vulnerability** is a defect or bug in code (e.g., buffer overflow, SQL injection) that an attacker directly exploits to bypass security controls or run unauthorized commands.
    - An **exposure** is an insecure system configuration or state (e.g., default passwords, exposed management ports, sensitive info leakage) that gives attackers unauthorized access or intelligence, even without a software bug.
- **Q5: why a User-Assigned Managed Identity beats a System-Assigned Managed Identity when provisioning containerized apps?**
  - **Ans:** Because it breaks the circular dependency between resource creation and RBAC role assignment.
