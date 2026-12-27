# Kubernetes ConfigMaps, Secrets, Probes & Rollbacks!

## Step 0: Enable Docker Desktop Kubernetes ( Local Cluster)

1. Open Docker Desktop -> click the Settings (gear icon) -> Kubernetes -> check Enable Kubernetes -> click Apply & restart.
2. Once the Kubernetes indicator at the bottom-left of Docker Desktop turns green, verify in PowerShell:
   - `kubectl config current-context`
   - `kubectl get nodes`

## Hands-On Kubernetes Lab

###  Part 1: ConfigMaps & Secrets (Externalizing App Configuration)

1. Official Docs: [Kubernetes ConfigMaps](https://kubernetes.io/docs/concepts/configuration/configmap/) | [Kubernetes Secrets](https://kubernetes.io/docs/concepts/configuration/secret/)
2. Step 1: `Create config.yaml` (ConfigMap + Secret)
   - Create a new folder K8s-Local-Lab and create config.yaml with two Kubernetes objects separated by `---`:
     1. Object 1 — ConfigMap (kind: ConfigMap): `apiVersion: v1` | `metadata: { name: app-config }`
        - `data:` add two keys: `APP_ENV: "production"` and `WELCOME_MSG: "Hello from Kubernetes ConfigMap"`
     2. Object 2 — Secret (kind: Secret): `apiVersion: v1` | `metadata: { name: app-secret }` | `type: Opaque` 
        - `stringData:` add `DB_PASSWORD: "SuperSecretK8sPassword123"` (using stringData lets you write plain text in YAML, and Kubernetes base64-encodes it automatically)
3. Apply & Verify:
   - `kubectl apply -f config.yaml`
   - `kubectl get configmap`
   - `kubectl get secret`

#### Interview Scenario Questions

- **Q1:** How do you pass non-sensitive configuration (like `APP_ENV=productio`n or a welcome banner) vs. sensitive credentials (like `DB_PASSWORD`) into a Pod without hardcoding them inside your Docker image?"
  - **Ans:** With the help of `ConfigMap` and `Secret`
    - **ConfigMap (`kind: ConfigMap`)**: Stores plain-text key-value pairs under `data:`.
    - **Secret (`kind: Secret`)**: Stores sensitive values under `stringData:` (plain text in YAML that Kubernetes automatically base64-encodes—note for interviews that **Secrets are base64-encoded, not encrypted at rest unless KMS/etcd encryption is enabled!**).

### Part 2: Liveness & Readiness Probes (Self-Healing & Zero-Downtime Traffic)

1. Official Doc: [Configure Liveness, Readiness and Startup Probes](https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/)
2. Step 2: `Create deployment.yaml` (Injecting Config + Adding Probes)
   1. Inject ConfigMap & Secret (`envFrom:`): Under your container (`- name: web`), add `envFrom:` containing two list items:
      - `- configMapRef: { name: app-config }`
      - `- secretRef: { name: app-secret }`
   2. Add Health Probes (`readinessProbe:` and `livenessProbe:`):
      - Under the same container, add `readinessProbe:` with `httpGet: { path: /, port: 80 }`, `initialDelaySeconds: 3`, `periodSeconds: 5.`
      - Add `livenessProbe:` with `httpGet: { path: /, port: 80 }`, `initialDelaySeconds: 10`, `periodSeconds: 10`.
3. Apply & Verify Environment Injection Inside a Running Pod:
   - `kubectl apply -f deployment.yaml`
   - `kubectl get pods`
   - `kubectl exec <paste-one-pod-name> -- env` >> (Look for APP_ENV=production, WELCOME_MSG=..., and DB_PASSWORD=... printed from inside the container!)

#### Interview Scenario Questions

- **Q1:** "What is the exact difference between a Liveness Probe and a Readiness Probe?"
  - **Ans:** With the help of `ConfigMap` and `Secret`
    - **Readiness Probe (`readinessProbe`)**: Checks if the **Pod is ready to receive user traffic**. If it fails, Kubernetes **removes the Pod's IP from the Service endpoints** (stops sending traffic to it) without restarting the container.
    - **Liveness Probe (`livenessProbe`)**: Checks if the app is **alive and not frozen/deadlocked**. If it fails, Kubernetes **kills and restarts the container** (RESTARTS increments).
.

### Part 3: Rolling Updates & Instant Rollbacks (kubectl rollout)

1. Official Doc: [Updating a Deployment](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#updating-a-deployment)
2. Repo : [K8s-Local-Lab](./K8s-Local-Lab)
3. Run these 4 commands to simulate a deployment update, inspect revision history, and roll back cleanly:
   1. Trigger a rolling update to a newer Nginx tag
      - `kubectl set image deployment/web-deploy web=nginx:1.28-alpine --record`
   2. Watch the zero-downtime rollout complete
      - `kubectl rollout status deployment/web-deploy`
   3. View deployment revision history (Interview favorite!)
      - `kubectl rollout history deployment/web-deploy`
   4. Roll back to the previous revision (nginx:1.27-alpine)
      - `kubectl rollout undo deployment/web-deploy`
      - `kubectl describe deployment web-deploy | Select-String "Image:"`

#### Interview Scenario Questions

- **Q1:** How do you pass non-sensitive configuration (like `APP_ENV=productio`n or a welcome banner) vs. sensitive credentials (like `DB_PASSWORD`) into a Pod without hardcoding them inside your Docker image?"
  - **Ans:** With the help of `ConfigMap` and `Secret`
    - **ConfigMap (`kind: ConfigMap`)**: Stores plain-text key-value pairs under `data:`.
    - **Secret (`kind: Secret`)**: Stores sensitive values under `stringData:` (plain text in YAML that Kubernetes automatically base64-encodes—note for interviews that **Secrets are base64-encoded, not encrypted at rest unless KMS/etcd encryption is enabled!**).

## Step 4: Clean Up Local Lab

1. `kubectl delete -f deployment.yaml`
2. `kubectl delete -f config.yaml`
