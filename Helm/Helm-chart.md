# [Helm Charts](https://helm.sh/docs/chart_template_guide/subcharts_and_globals/)

- [Helm](https://helm.sh/docs/topics/charts/) uses a packaging format called charts. A chart is a collection of files that describe a related set of Kubernetes resources. 
- Helm Charts—the package manager for Kubernetes! Think of Helm just like Terraform modules, except for Kubernetes YAML files: instead of copy-pasting `deployment.yaml`, `service.yaml`, and `config.yaml` for Dev, QA, and Prod, you create one **reusable Helm Chart** and swap values using `values.yaml`.
- A Helm package that contains information sufficient for installing a set of Kubernetes resources into a Kubernetes cluster.

## Step 0: Install Helm on Windows

1. Check in PowerShell: `helm version`
2. If not installed, install via winget or Chocolatey: `winget install Helm.Helm`

## Hands-On Helm Lab

### Step 1: Scaffold a Starter Chart & Inspect Its Anatomy

1. Official Docs: [Helm Charts Guide](https://helm.sh/docs/topics/charts/) | [Helm Built-in Objects (Values, Release, Chart)](https://helm.sh/docs/chart_template_guide/builtin_objects/)
2. Create new folder. `mkdir helm-local-lab && cd helm-local-lab`
3. Run `helm create my-web-chart`
4. Inspect the 4 Key Files Inside `my-web-chart/`.
   1. **`Chart.yaml`** — Metadata about the chart itself (chart `name`, `version`, and `appVersion`).
   2. **`values.yaml`** — Default configuration variables (like `replicaCount: 1`, `image.repository`, `image.tag`, `service.type`, `service.port`)—analogous to Terraform's `variables.tf` / `terraform.tfvars`!
   3. **`templates/`** — Contains Kubernetes manifest templates (`deployment.yaml`, `service.yaml`, etc.) with Go-template placeholders like `{{ .Values.replicaCount }}` and `{{ .Release.Name }}`.
   4. **`charts/`** — Folder for any dependent sub-charts (like Redis or PostgreSQL).

### Step 2: Render Templates Locally Without Deploying (`helm template` & `helm lint`)

1. Two most important CI/CD validation commands in Helm:
   - Validate chart syntax and best practices: `helm lint ./my-web-chart`
   - Render final Kubernetes YAML locally to inspect how values get injected: `helm template demo-release ./my-web-chart`

### Step 3: Install, Override Values (`--set` & `-f`), Upgrade, and Rollback!

1. Install the chart onto Docker Desktop Kubernetes:
   1. `helm install my-app ./my-web-chart --set replicaCount=2 --set image.tag=1.27-alpine`
   2. `kubectl get pods`
   3. `helm list`
2. Test Multi-Environment Value Overrides: Create `prod-values.yaml` file outside the chart folder overriding `replicaCount: 3` and `image.tag: 1.28-alpine`, then upgrade your release:

    ```yaml
    replicaCount: 3
    image:
      tag: "1.28-alpine"
    ```

   1. `helm upgrade my-app ./my-web-chart -f ./my-web-chart/prod-values.yaml`
   2. `kubectl get pods`
   3. `helm history my-app`
3. Instant Helm Rollback
   1. `helm rollback my-app 1`
   2. `kubectl get pods`

### Step 4: Clean Up Local Release

- `helm uninstall my-app`
