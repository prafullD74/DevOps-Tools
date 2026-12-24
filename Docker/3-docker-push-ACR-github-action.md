# Automate Docker Build & Push to ACR via GitHub Actions

- [Step 1: Verify RBAC Permissions on Your Entra ID App Registration](#step-1-verify-rbac-permissions-on-your-entra-id-app-registration)
- [Step 2: Upload Your Multi-Stage App Files to GitHub (Docker/Node-ACR-Demo/)](#step-2-upload-your-multi-stage-app-files-to-github-dockernode-acr-demo)
- [Step 3: Create the Docker CI Workflow (.github/workflows/docker-acr.yml)](#step-3-create-the-docker-ci-workflow-githubworkflowsdocker-acryml)
- [Interview Questions](#interview-questions)

## Step 1: Verify RBAC Permissions on Your Entra ID App Registration

> Verify your App Registration (AZURE_CLIENT_ID) has either `AcrPush` or `Container Registry Repository Contributor` assigned on `acrprafull963` so the GitHub runner can push Docker images without admin passwords.

1. [List role assignments for a managed identity](https://learn.microsoft.com/en-us/azure/role-based-access-control/role-assignments-list-cli#list-role-assignments-for-a-managed-identity)
   - [`az ad sp list`](https://learn.microsoft.com/en-us/cli/azure/ad/sp?view=azure-cli-latest#az-ad-sp-list) To get the principal ID of a system-assigned managed identity `az ad sp list --display-name "{name}" --query [].id --output tsv`
   - `az ad sp list --display-name "azure-cli-2026-11-28-05-13-27" --query [].id --output tsv`
   - Get the details of a service principal with appId. `az ad sp show --id <00000000-0000-0000-0000-000000000000>`
2. Use [`az role assignment list`](https://learn.microsoft.com/en-us/cli/azure/role/assignment?view=azure-cli-latest#az-role-assignment-list) to list the role assignments. By default, only role assignments for the current subscription will be displayed. 
   - `az role assignment list --assignee <00000000-0000-0000-0000-000000000000> --all -o table`
   - `az role assignment list --assignee <00000000-0000-0000-0000-000000000000> --all --query "[].{Role:roleDefinitionName, Scope:scope}" -o table`
   - `az role assignment list --assignee <00000000-0000-0000-0000-000000000000> --scope "/subscriptions/f3075d49-4d09-4aee-89fc-e0947e22bc03/resourceGroups/Remote-State-Storage-Github-Action/providers/Microsoft.ContainerRegistry/registries/acrprafull963" --include-inherited -o table`
   - `az role assignment list --assignee <00000000-0000-0000-0000-000000000000> --scope "/subscriptions/f3075d49-4d09-4aee-89fc-e0947e22bc03/resourceGroups/Remote-State-Storage-Github-Action/providers/Microsoft.ContainerRegistry/registries/acrprafull963" --include-inherited --query "[].{Role:roleDefinitionName, Scope:scope}" -o table`
3. We have previoulsy created `acrprafull963` in **RBAC Registry Permissions** mode, hence `Contributor` alone does not grant `data-plane` permission to push Docker images.
4. Grant Push Permissions, can chosse any one role.
   1. To push to ACR it needs `AcrPush` 

         ```powershell
         az role assignment create --assignee <00000000-0000-0000-0000-000000000000> --role "AcrPush" --scope "/subscriptions/f3075d49-4d09-4aee-89fc-e0947e22bc03/resourceGroups/Remote-State-Storage-Github-Action/providers/Microsoft.ContainerRegistry/registries/acrprafull963"
         ```

   2. To assign `Container Registry Repository Contributor` (the exact data-plane role for ABAC/RBAC-mode registries, alongside AcrPush if needed) then Run.

         ```powershell
         az role assignment create --assignee "<00000000-0000-0000-0000-000000000000>" --role "Container Registry Repository Contributor" --scope "/subscriptions/f3075d49-4d09-4aee-89fc-e0947e22bc03/resourceGroups/Remote-State-Storage-Github-Action/providers/Microsoft.ContainerRegistry/registries/acrprafull963"
         ```

   3. Verify the  ROle assigment ` az role assignment list --assignee "<00000000-0000-0000-0000-000000000000>" --all --query "[].{Role:roleDefinitionName, Scope:scope}" -o table`

## Step 2: Upload Your Multi-Stage App Files to GitHub (Docker/Node-ACR-Demo/)

1. Create a clean folder in your repo, containing your 3 multi-stage app files: package.json, index.js, Dockerfile
2. Repo [Node-ACR-Demo](./Node-ACR-Demo)  

## Step 3: Create the Docker CI Workflow (.github/workflows/docker-acr.yml)

1. Official Docs: [Docker Build and Push Action (docker/build-push-action)](https://github.com/docker/build-push-action) | [Azure Container Registry Login Action (azure/acr-login or az acr login)](https://learn.microsoft.com/en-us/azure/container-registry/container-registry-tutorial-quick-task)
2. [Docker Build GitHub Actions](https://docs.docker.com/build/ci/github-actions/) | [Docker GitHub Builder architecture](https://docs.docker.com/build/ci/github-actions/github-builder-architecture/)
3. File
   1. Workflow files use YAML syntax, and must have either a `.yml` or `.yaml` file extension.
   2. Store workflow files in the `.github/workflows` directory of your repository.
   3. `name` The name of the workflow.
   4. To automatically trigger a workflow, use [`on`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#on) to define which events can cause the workflow to run. For a list of available events, see [Events that trigger workflows](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows).
      - `push` event has a [`branches`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#using-filters) filter that causes your workflow to run only when a push to a branch that matches the branches filter occurs, instead of when any push occurs.
      - [`path`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#example-including-paths) matches a pattern in the paths filter, the workflow runs.
   5. Use [`permissions`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#permissions) to modify the default permissions granted to the GITHUB_TOKEN, adding or removing access as required, so that you only allow the minimum required access.
      - `id-token: write` requires to fetch an OpenID Connect (OIDC) token.
      - `contents` work with the contents of the repository. `contents: read` permits an action to list the commits, and `contents: write` allows the action to create a release.
   6. [`jobs`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#jobs) : A workflow run is made up of one or more `jobs`, which run in parallel by default.
      - Use `jobs.<job_id>` to give your job a unique identifier. 
      - A job contains a sequence of tasks called [`steps`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax?search-overlay-input=checkout%40v4&search-overlay-ask-ai=true#jobsjob_idsteps). Steps can run commands, run setup tasks, or run an action in your repository
      - [`name:`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax?search-overlay-input=checkout%40v4&search-overlay-ask-ai=true#jobsjob_idstepsname) A name for your step to display on GitHub.
      - [`runs-on:`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax?search-overlay-input=checkout%40v4&search-overlay-ask-ai=true#jobsjob_idruns-on) to define the type of machine to run the job on. The destination machine can be either a [GitHub-hosted runner](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax?search-overlay-input=checkout%40v4&search-overlay-ask-ai=true#choosing-github-hosted-runners), larger runner, or a self-hosted runner.
      - [`uses:`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax?search-overlay-input=checkout%40v4&search-overlay-ask-ai=true#jobsjob_idstepsuses) Selects an action to run as part of a step in your job. An action is a reusable unit of code.
        - The part after `@` in `uses: actions/checkout@v4` is a `Git ref` in the action's repository: a tag, branch, or commit SHA. GitHub fetches the action's code at that ref when the job starts.
        - We strongly recommend that you include the version of the action you are using by specifying a Git ref, SHA, or Docker tag. If you don't specify a version, it could break your workflows or cause unexpected behavior when the action owner publishes an update.
        - [**ACTIONS**](https://github.com/marketplace?type=actions) use to search.
        - For [Azure Login Action](https://github.com/marketplace/actions/azure-login)
      - `actions/checkout@v4` is a GitHub Action that checks out your repository’s code so subsequent workflow steps can access it. `actions/checkout` uses `GITHUB_REF` by default, it checks out the merge branch.
        - `GITHUB_REF` is set to `refs/pull/PULL_REQUEST_NUMBER/merge`
        - `GITHUB_SHA` is the SHA of the merge commit on the merge branch
        - `fetch-depth: 0` is the one you'll use most, for tools that need git history.

        ```yaml
        - uses: actions/checkout@v4
          with:
            fetch-depth: 0          # full history (default is 1 commit)
            ref: main               # branch, tag or SHA to check out
            submodules: true        # also fetch submodules
            persist-credentials: false  # don't leave the token in git config
            path: app               # check out into a subfolder
            ```

      - [`shell:`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax?search-overlay-input=checkout%40v4&search-overlay-ask-ai=true#jobsjob_idstepsshell) Use built-in `shell` keywords, or you can define a custom set of shell options. The shell command that is run internally executes a temporary file that contains the commands specified in the run keyword.

      - [`with:`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax?search-overlay-input=checkout%40v4&search-overlay-ask-ai=true#jobsjob_idstepswith) A map of the input parameters defined by the action. Each input parameter is a key/value pair. Input parameters are set as environment variables.
      - [`tags:`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax?search-overlay-input=checkout%40v4&search-overlay-ask-ai=true#onpushbranchestagsbranches-ignoretags-ignore) Use the `tags` filter when you want to include tag name patterns or when you want to both include and exclude tag names patterns. Use the `tags-ignore` filter when you only want to exclude tag name patterns.
      - [Filter pattern cheat sheet](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#filter-pattern-cheat-sheet)

## Interview Questions

- **Q1:** Why do we tag Docker images with ${{ github.sha }} (Git commit hash) instead of only :latest in CI/CD?
  - **Ans:** `:latest` is mutable and gets overwritten on every build, making rollbacks impossible. Tagging every image with the unique Git commit SHA (github.sha) gives you 100% traceability from production back to the exact code commit and enables instant rollbacks.
- **Q2:** How does GitHub Actions push to a private ACR without storing DOCKER_USERNAME or DOCKER_PASSWORD secrets?
  - **Ans:** Through OIDC Federated Identity (azure/login@v2) paired with az acr login --name acrprafull963 and the AcrPush RBAC role—zero static passwords are stored anywhere.
