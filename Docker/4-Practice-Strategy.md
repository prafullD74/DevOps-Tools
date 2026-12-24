# Practice Strategy: 3 Focused Drills

## Drill 1: Python Flask Web App Dockerfile (Multi-Stage + Non-Root User)

- [Installing Python modules](https://docs.python.org/3/installing/index.html)
- A virtual environment is a semi-isolated Python environment that allows packages to be installed for use by a particular application, rather than being installed system wide. [**`venv`**](https://docs.python.org/3/library/venv.html) is the standard tool for creating virtual environments. It defaults to installing pip into all created virtual environments.
- [Creating Virtual Environments](https://packaging.python.org/en/latest/tutorials/installing-packages/#creating-virtual-environments) `python3 -m venv <DIR> source <DIR>/bin/activate`

    ```bash
    RUN python -m venv /opt/venv && /opt/venv/bin/pip install --no-cache-dir -r requirements.txt
    ```

  1. `python -m venv /opt/venv`
     - `python -m venv` runs Python's built-in Virtual Environment module.
     - `/opt/venv` creates a self-contained folder at `/opt/venv` containing its own isolated copy of `python`, `pip`, and a `lib/` folder where third-party packages (like `flask`) get installed.
  2. `&&` Chains the two commands together so the second command only runs if the first command succeeds.
  3. `/opt/venv/bin/pip install --no-cache-dir -r requirements.txt`
     - Uses the `pip` inside `/opt/venv/bin/` (instead of the global system `pip`) so `flask` and all its dependencies get installed neatly inside `/opt/venv`.
     - `--no-cache-dir` tells `pip` not to save downloaded `.whl` installer files inside the container, keeping the image even smaller.
- RUN docker container and check `http://localhost:5000`.

    ```powershell
    docker build -t python-demo:v1 .
    docker run -d -p 5000:5000 --name py-test python-demo:v1
    ```

- Flask is the fastest starting point a working web server is six lines of code. Django is better when you need user authentication, an admin panel, and a database from day one.
  - Key Notes
    - A Python web app needs a framework (Flask or Django), a database (SQLite for dev, PostgreSQL for production), and a hosting platform (Render, Railway, or PythonAnywhere)
    - All secrets (database URL, secret key, API keys) go in environment variables, never in source code.
  - Planning Your Web App
    - Before writing code, answer three questions: What does it do? What data does it store? Who uses it?
    - [Python web development guide](https://openpython.org/articles/python-web-development)
- Interview Note: Notice host="0.0.0.0" in app.run(...)—by default, Flask binds to 127.0.0.1 inside the container, which blocks external traffic coming from outside the container! Binding to 0.0.0.0 is mandatory for containerized web apps.)
- **Q:1** Why Use `/opt/venv` in a Multi-Stage Dockerfile?
  - **Ans:** In Node.js, `npm install` puts all libraries into one obvious folder (`./node_modules`). In Python, global `pip install` scatters files across multiple system directories (`/usr/local/lib/python3.12/site-packages`, `/usr/local/bin`, etc.), making them messy to copy into Stage 2. By installing everything into `/opt/venv` in Stage 1:
    1. Clean 1-Line Copy: In Stage 2, you simply run `COPY --from=builder /opt/venv /opt/venv` to bring every installed Python library across in one clean folder.
    2. Automatic Activation (`ENV PATH="/opt/venv/bin:$PATH"`): Putting `/opt/venv/bin` at the very front of Linux's PATH variable means whenever `CMD ["python", "app.py"]` runs, Linux automatically uses `/opt/venv/bin/python` — which already sees `flask` without needing to run `source activate`!

## Drill 2: Writing your PR-aware Python Docker CI/CD workflow

1. How & When to Use `if:` Conditions in GitHub Actions
   - **When to use `if:`**: Use `if:` at the job level (to skip an entire job) or at the step level (to skip a single step) whenever a task should only run under certain conditions—such as pushing images only on `main `(`push`), skipping deployments on `pull_request`, or running cleanup even if a previous step fails (`if: always()`).
   - How GitHub evaluates `if:`:
     1. Write a comparison expression (for example, `github.event_name == 'push'` or `github.ref == 'refs/heads/main'`).
     2. Notice you do not need `${{ ... }}` around `if:` (GitHub evaluates `if:` as an expression automatically), except when passing a boolean inside `with:`—like `push: ${{ github.event_name == 'push' }}`, which you also wrote 100% correctly!
2. Github-Action-workflow:
   1. Triggers (`on:`):
      - Configure both `push` (targeting `main`) and `pull_request` (targeting `main`).
      - Filter `paths:` on both triggers so the workflow only runs when files inside `Docker/Python-Demo/**` (or `.github/workflows/python-acr.yml` on `push`) change.
   2. Permissions (`permissions:`):
      - Add `id-token: write` and `contents: read` (mandatory for Azure OIDC login).
   3. Job & Steps (`jobs:` -> `ubuntu-latest`):
      - must first define a job ID key  before `name:`, `runs-on:`, and `steps:`
      - Step 1: Checkout code (`actions/checkout@v4`).
      - Step 2 (PR Build Verification / Test Step): Run `docker build --target builder ./Docker/Python-Demo` (or `python -m py_compile Docker/Python-Demo/app.py`) so every Pull Request verifies there are no syntax errors or broken Python dependencies before merging!
      - Step 3 (Conditional Azure Login — `push` only!):
        - Add `if: github.event_name == 'push'` on `azure/login@v2` (and pass your 3 OIDC secrets under `with:`).
        - Why this is a great interview point: If someone opens a Pull Request from a forked repo, PRs don't have access to repository secrets—skipping Azure login and ACR push on `pull_request` keeps PR checks fast, safe, and error-free!
      - Step 4 (Conditional ACR Login — `push` only!):
        - Add `if: github.event_name == 'push'` and run `az acr login --name acrprafull963`.
      - Step 5 (Setup Docker Buildx): `docker/setup-buildx-action@v3`.
      - Step 6 (Build & Conditional Push — `docker/build-push-action@v6`):
        - Set `context: ./Docker/Python-Demo`
        - Set `push: ${{ github.event_name == 'push' }}` (this automatically builds the full multi-stage image on PRs without pushing it, and builds + pushes on `main!`)
        - Set `tags: |` with `acrprafull963.azurecr.io/python-demo:${{ github.sha }}` and `acrprafull963.azurecr.io/python-demo:latest`.
3. YAML keys in GitHub Actions are strictly case-sensitive

## Drill 3: End-to-End Continuous Deployment (CD)

### Step 1: Provision the Target Azure Web App via Terraform | [ACR-image-to-Liunx-web-app](./ACR-image-to-Liunx-web-app/)

1. Repo: [Azure Web App via Terraform](./) | [Docker-AzureACR-TF](./Docker-AzureACR-TF.md) | 
2. Set `docker_image_name = "python-demo:latest"` (initially) and `docker_registry_url = "https://azurecr.io"`
3. Port Setting for Flask (WEBSITES_PORT): `app_settings` block, set `"WEBSITES_PORT" = "5000"` so Azure App Service routes incoming HTTP traffic to port 5000 inside your container!
4. Run terraform apply -auto-approve and note your Web App name (e.g., pythonwebapp1963) and Resource Group name.

### Step 2: Create new workflow with using existing workflow `.github/workflows/python-acr-webapp.yml`

1. Copy code of exiting python-acr.yml to new workflow python-acr-webapp.yml
2. Add a Second Job (deploy-webapp) to .github/workflows/python-acr-webapp.yml
3. Now upgrade your existing CI workflow into a full CI/CD pipeline by adding a `deploy-webapp` job below your `build-python` job:
   1. Job-Level Controls (deploy-webapp:):
      - `needs: build-python` — Waits until the Docker image finishes building and pushing to `acrprafull963`.
      - `if: github.event_name == 'push' && github.ref == 'refs/heads/main'` — Ensures Pull Requests never deploy unmerged code.
      - `runs-on: ubuntu-latest`
      - (Optional Upgrade: Add environment: production if you want your manual approval gate before updating the Web App!)
   2. Steps Inside `deploy-webapp`:
      - Step 1 (`azure/login@v2`): Log into Azure via OIDC using your 3 secrets (AZURE_CLIENT_ID, AZURE_TENANT_ID, AZURE_SUBSCRIPTION_ID). (Remember: new job = fresh runner VM, so you must log in again!)
      - Step 2 (`azure/webapps-deploy@v3` or `az webapp config container set`):
      - Official Action: [Azure webapps-deploy Action](https://github.com/Azure/webapps-deploy)
      - Set `app-name:` to your Web App name (`pythonwebapp1963`).
      - Set `images:` to `acrprafull963.azurecr.io/python-demo:${{ github.sha }}` — Notice how passing ${{ github.sha }} forces Azure App Service to pull the exact new image tag created in Job 1 rather than caching an old `:latest` tag!

### Step 3: Test the Full End-to-End Automated Rollout!

1. Edit one line in `Docker/Flask-Webapp-docker/app.py` on GitHub (for example, change the text to `"<h1>Version 2 — Deployed Automatically via GitHub Actions!</h1>"`) and commit to main.
2. Watch the Actions tab: Job 1 builds & pushes, and Job 2 automatically updates `pythonwebapp1963`.
3. Refresh `https://azurewebsites.net` in Chrome to see Version 2 live!

## Interview

- **Q1:** Difference Between `#jobs` vs. `#jobsjob_idname`?
  - **Ans:** Checkout
    - `jobs:` (#jobs): The top-level container block that holds all the jobs in your workflow (`jobs:`).
    - `jobs.<job_id>.name` (#jobsjob_idname): An optional display label inside a specific job (`docker:` is your `job_id`, and `name: build and push` is the friendly text shown in the GitHub Actions UI instead of the raw `docker` ID).

