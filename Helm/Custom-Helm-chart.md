# Custom Helm chart

## Step 1: Scaffold & Clean Up the Default Boilerplate

1. Create a fresh project inside `\Helm-Local-Lab`.
   - Scaffolding means generating the initial project structure and starter files automatically.
   - scaffold a new chart: `helm create python-demo-chart`
2. Open `python-demo-chart/templates/`
   - Boilerplate is the default starter code the scaffolding tool generates.
   - `helm create` generates extra boilerplate files you don't need right now (`ingress.yaml`, `hpa.yaml`, `serviceaccount.yaml`). 
   - Keep `deployment.yaml`, `service.yaml`, and `_helpers.tpl` (or build clean minimal versions of `deployment.yaml` and `service.yaml`)

## Step 2: Customize Chart.yaml and values.yaml

1. In `Chart.yaml`:
   - Update `description: A Helm chart for the Python Flask demo app`
   - Update `appVersion: "1.0.0"` (Interview distinction: version is the Helm chart version, whereas appVersion is your application's release version!).
2. In values.yaml2. :
   - Set `replicaCount: 2`
   - Under `image:`:
     - `repository: python-demo` (uses your local Docker Desktop image `python-demo:v1`—or set `acrprafull963.azurecr.io/python-demo` if pulling from ACR)
     - `tag: "v1"`
     - `pullPolicy: IfNotPresent` (crucial for local Docker Desktop Kubernetes so it uses your local image without failing trying to pull from Docker Hub!)
   - Under `service:`:
     - `type: NodePort` (lets you open your app directly in Chrome on `http://localhost:<NodePort>` on Docker Desktop!)
     - `port: 80`
     - `targetPort: 5000` (your Flask app's container port)
   - Add a custom `config:` section at the bottom of values.yaml:
     - `appEnv: "production"`
     - `welcomeMsg: "Hello from Custom Helm Chart!"`

## Step 3: Wire Go Templates in templates/ (`deployment.yaml`, `service.yaml`, `configmap.yaml`)

- Official Doc: [Helm Template Functions and Pipelines](https://helm.sh/docs/chart_template_guide/function_list/)
- What to Write Inside `templates/`:
  1. **`templates/configmap.yaml`**: Create a `ConfigMap` named `{{ .Release.Name }}-config` with `APP_ENV: {{ .Values.config.appEnv | quote }}` and `WELCOME_MSG: {{ .Values.config.welcomeMsg | quote }}`. 

      ```yaml
      apiVersion: v1
      kind: ConfigMap
      metadata:
        name: {{ .Release.Name }}-config
      data:
        APP_ENV: {{ .Values.config.appEnv | quote }}
        WELCOME_MSG: {{ .Values.config.welcomeMsg | quote }}
      ```

  2. **`templates/deployment.yaml`**:
     - Use `replicas: {{ .Values.replicaCount }}`
     - Use `image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"` and `imagePullPolicy: {{ .Values.image.pullPolicy }}`
     - Set `containerPort: {{ .Values.service.targetPort }}` for (5000).
     - Add `envFrom:` right after `protocol: TCP`:

        ```yaml
                  envFrom:
                    - configMapRef:
                        name: {{ .Release.Name }}-config
        ```

     - Update `readinessProbe` and `livenessProbe` to point to `port: 5000`.
       - Because `deployment.yaml` uses `{{- with .Values.livenessProbe }}` and `{{- with .Values.readinessProbe }}`, open **python-demo-chart/values.yaml** and check the `livenessProbe:` and `readinessProbe:` blocks—by default they point to `port: http` (which automatically maps to `containerPort` named `http`).
       - Since your `containerPort: {{ .Values.service.targetPort }}` (`5000`) as `name: http`, keeping `port: http` in values.yaml automatically routes both probes to port 5000!
  3. **`templates/service.yaml`**:
     - Set `type: {{ .Values.service.type }}, port: {{ .Values.service.port }}`, and `targetPort: {{ .Values.service.targetPort }}`.

## Step 4: Lint, Render, Install & Test in Chrome!

1. Validate syntax and inspect rendered YAML:
   - `helm lint ./python-demo-chart`
   - `helm template test-py ./python-demo-chart`
2. Install onto Docker Desktop Kubernetes:
   - `helm install py-release ./python-demo-chart`
      - Uninstall the Failed Release
        - `helm uninstall py-release`
   - `helm upgrade --install py-release ./python-demo-chart`
      - Interview Tip: In CI/CD pipelines like GitHub Actions, teams always run `helm upgrade --install` instead of `helm install` because it cleanly installs if the release doesn't exist yet and upgrades/repairs it if it already exists!
   - `kubectl get pods`
   - `kubectl get svc`
3. Look at the `PORT(S)` column on `kubectl get svc` (e.g., 80:31234/TCP), open `http://localhost:<NodePort>` in Chrome to see your Flask app live.
4. Two Instant Ways to Open Your App Right Now
   1. Option 1: Use kubectl port-forward
      - `kubectl port-forward svc/py-release-python-demo-chart 8088:80`
      - then open `http://localhost:8088`
      - So hitting `localhost:8088` -> hits Service port `80` -> hits Flask container port `5000`.
      - Directly to a Pod on Port 5000 (kubectl port-forward pod/<pod-name> 5000:5000):
        - `kubectl port-forward pod/py-release-python-demo-chart-968f9d865-bjj7n 5000:5000`
   2. Option 2: Switch service.type to LoadBalancer in Helm
      - `helm upgrade py-release ./python-demo-chart --set service.type=LoadBalancer`
      - `kubectl get svc`
      - Once `EXTERNAL-IP` shows `localhost`, open `http://localhost` in Chrome!
5. Verify the Service's selector matches your Pods' labels (`Endpoints` should show two Pod IPs, not `<none>`):
   - `kubectl describe svc py-release-python-demo-chart`
   - `kubectl describe pods <pod name>`
6. Exact traffic flow so you can see where every port sits:

    ```text
    Your Chrome Browser          Kubernetes Service              Flask Container (Pod)
    http://localhost:8088   ──►  Service Port: 80           ──►  containerPort: 5000
    (via port-forward)           (targetPort: 5000)              (Flask listening on 5000)
    ```

## Step 5: Final Verification

1. Verify your custom `ConfigMap` inside one of the Pods:
   - `kubectl exec py-release-python-demo-chart-968f9d865-bjj7n -- env`
2. Clean up with `helm uninstall py-release` when done!

### Helm automatically injected 5000 into both rendered files!

> Here are the exact lines from your own helm template output showing where 5000 landed:

1. In `values.yaml` (your input variables): 
   - You set targetPort: 5000 under `service:`.
2. In `templates/service.yaml` (rendered by Helm):
	 - `targetPort: {{ .Values.service.targetPort }}` became `targetPort: 5000`.
3. In `templates/deployment.yaml` (rendered by Helm):
	 - `containerPort: {{ .Values.service.targetPort }}` became `containerPort: 5000`.
4. That is the whole power of Helm: you only defined `targetPort: 5000` once in `values.yaml`, and Helm automatically wired it into both the **Service** and the **Deployment**!
