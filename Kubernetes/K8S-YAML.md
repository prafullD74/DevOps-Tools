# Kubernetes YAML

- Kubernetes Objects & YAML Anatomy (apiVersion, kind, metadata, spec, status): [Understanding Kubernetes Objects](https://kubernetes.io/docs/concepts/overview/working-with-objects/)
- Labels and Selectors (matchLabels vs. Service selector): [Labels and Selectors](https://kubernetes.io/docs/concepts/overview/working-with-objects/labels/)
- Kubernetes API Overview (v1 vs. apps/v1): [The Kubernetes API](https://kubernetes.io/docs/concepts/overview/kubernetes-api/)
- Deployments vs. ReplicaSets vs. Pods: [Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/) | Kubernetes Docs

## 1. The 4 Mandatory Top-Level Fields of Every Kubernetes YAML

> Every single Kubernetes object (Pod, Deployment, Service, ConfigMap, Secret) follows this exact 4-part skeleton:

1. **`apiVersion`**: — Tells the Kubernetes API Server which version of the schema to use to validate this object.
2. **`kind`**: — Tells Kubernetes what type of object you are creating (`Pod`, `Deployment`, `Service`, `ConfigMap`, `Secret`, `Ingress`). Always PascalCase (capitalized).
3. **`metadata`**: — Identifies the object using `name:` (must be unique within a namespace), `namespace:` (defaults to `default`), and `labels:` (key-value tags used by Services and Deployments to find Pods).
4. **`spec`**: — Defines your **Desired State** (what you want Kubernetes to maintain—such as `replicas: 2`, container `image:`, `ports:`, or `readinessProbe:`).
5. (Interview Bonus: Kubernetes also manages a hidden 5th field called `status:`—the **Actual State** observed in the cluster. Kubernetes controllers continuously work in a loop to make `status` match your `spec`!)

## 2. Why `v1` vs. `apps/v1`? (API Groups Explained)

> When Kubernetes was first created, everything lived inside one giant "core" API called `v1`. As Kubernetes grew, new features were organized into modular [**API Groups**](https://kubernetes.io/docs/reference/kubernetes-api/group-versions/) (`<group>/<version>`) so teams could evolve features independently without breaking core objects:

| `apiVersion` | API Group| Which Objects Use It| Why |
|---|---|---|---|
| `v1` | Core (Legacy) Group | `Pod`, `Service`, `ConfigMap`, `Secret`, `Namespace`, `PersistentVolumeClaim` | Original foundational building blocks of Kubernetes. |
| `apps/v1` | `apps` Group | `Deployment`, `StatefulSet`, `DaemonSet`, `ReplicaSet` | Workload controllers that manage how Pods are scheduled, scaled, and updated. |
| `networking.k8s.io/v1` | `networking` Group | `Ingress`, `NetworkPolicy` | Advanced HTTP routing and Pod-to-Pod firewall rules. |
| `rbac.authorization.k8s.io/v1` | `rbac` Group	| `Role`, `ClusterRole`, `RoleBinding` | Kubernetes internal permissions and access control. |

- Can check the exact `apiVersion` for any resource right from your terminal without memorizing anything using `kubectl api-resources` (look at the `APIVERSION` and `KIND` columns)!
- The [REST API](https://kubernetes.io/docs/reference/using-api/) is the fundamental fabric of Kubernetes. All operations and communications between components, and external user commands are REST API calls that the API Server handles. Consequently, everything in the Kubernetes platform is treated as an API object and has a corresponding entry in the [API](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.38/).

## 3. Why a Deployment Has Two metadata: and Two spec: Sections\

> why deployment.yaml looks nested:

- **Outer `metadata:` & `spec:`**: Describes the **Deployment controller itself** (its name `web-deploy` and how many copies `replicas: 2` it should maintain).
- **Inner `template:` -> `metadata:` & `spec:`**: Acts as the **cookie-cutter blueprint for the Pods** that the Deployment creates (what labels each Pod gets and which containers run inside each Pod).
- **`selector.matchLabels` vs. `template.metadata.labels`**: The Deployment uses `selector.matchLabels` to count how many Pods it currently owns—so those labels must match `template.metadata.labels` identically, or Kubernetes rejects the YAML!
