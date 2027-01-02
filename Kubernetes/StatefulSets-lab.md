# [StatefulSets](https://kubernetes.io/docs/concepts/workloads/controllers/statefulset/)

- A StatefulSet is a Kubernetes workload controller used to manage stateful applications—applications that need to remember data, keep a permanent identity, or start up in a specific order (like databases, message brokers, or distributed clusters).

## Difference between a Deployment and a StatefulSet:

1. **Deployment (Stateless)**: Pods are like cattle. If one dies, Kubernetes replaces it with a new one that has a random name (e.g., app-7f8d9-xk2p) and doesn't care about the old pod's identity or local data. Example: Spring Boot web API.
2. **StatefulSet (Stateful)**: Pods are like pets. Each pod gets a unique, sticky name, its own dedicated storage, and a predictable lifecycle. Example: PostgreSQL, MongoDB, Redis, Kafka, or Elasticsearch.

## The 4 Core Concepts of a StatefulSet

1. **Stable, Predictable Network Identity:**
   - Instead of random hashes, pods are named with a zero-based index: `web-0`, `web-1`, `web-2`. If `web-1` crashes and restarts, it comes back as `web-1` with the exact same hostname.
2. **Headless Service (No Load Balancer IP):**
   - A normal Kubernetes Service gives you a single virtual IP that load-balances traffic randomly. A StatefulSet pairs with a **Headless Service** (its cluster IP is set to `None`). This creates a direct DNS record for each individual pod (e.g., `web-0.nginx.default.svc.cluster.local`), which is how database replicas find the primary node.
3. **Stable, Dedicated Storage (volumeClaimTemplates):**
   - Unlike a Deployment where multiple pods might share a volume, a StatefulSet uses a template to automatically create a **separate PersistentVolumeClaim (PVC)** for every single pod (e.g., **data-web-0**, **data-web-1**).
   - On AKS, this provisions separate Azure Managed Disks for each pod. If `web-0` dies and moves to a different node, its exact disk (`data-web-0`) reattaches to it.
4. **Ordered Deployment, Scaling, and Termination:**
   - **Scale up / Start:** Creates `0`, waits until it is `Running` and `Ready`, then creates `1`, then `2`.
   - **Scale down / Delete:** Terminates in reverse order—removes `2` first, waits, then `1`, then `0`.
   - (Important catch:) Deleting a StatefulSet or scaling it down does not automatically delete the PVCs/disks—Kubernetes protects your data by keeping them.

## Step-by-Step Lab Guide

### Step 1: Write and Apply a Headless Service

Create a YAML manifest for a Kubernetes Service.

- Name it something simple (like `nginx`).
- Set the port to `80`.
- The crucial setting: set the cluster IP field explicitly to `None` so Kubernetes knows it's a headless service.
- Match the selector label to the label you will give your StatefulSet pods.
- Apply it to your cluster.
  - `kubectl apply -f service.yaml`

### Step 2: Write and Apply a StatefulSet

Create a YAML manifest for a StatefulSet with 2 or 3 replicas using a lightweight image (like nginx).

- **Match the Service Name:** Point the StatefulSet's service name field to the exact name of the Headless Service from Step 1.
- **Define Pod Labels & Container:** Give the pod template the matching label and expose port 80.
- **Add Storage:** Use a Volume Claim Template requesting a small amount of storage (e.g., `100Mi`) with ReadWriteOnce access mode, and mount it into the container (for Nginx, /usr/share/nginx/html).
  - Step 1: Create Your Custom StorageClass `storageclass.yaml`
    - Apply it and verify:
      - `kubectl apply -f storageclass.yaml`
      - `kubectl get sc` or `kubectl get storageclass`
  - Step 2: Set the Size to 100Mi in `statefulset.yaml`
- Apply it to your cluster.
  - `kubectl apply -f statefulset.yaml`

### Step 3: Observe the Ordered Startup

Open a watch on your pods right after applying the StatefulSet.

- Watch them come up one by one: `kubectl get pods -w`
- Notice how pod `-0` is created and reaches `Running / Ready` before pod `-1` is even created.
- List your PVCs—notice how Kubernetes automatically created separate PVCs named after the template and each pod index (`...-0`, `...-1`).
- Verify the separate disks were created: `kubectl get pvc`

### Step 4: Test Sticky Identity & DNS

Spin up a temporary busybox/curl pod or exec into one of your pods to test two things:

1. Run an `nslookup` against the individual pod DNS names (format: `<pod-name>.<service-name>.<namespace>.svc.cluster.local`). Confirm each resolves directly to that specific pod's IP.
   - Check Pod IP: `kubectl describe pods web-0`
   - Check all 3 PVCs: `kubectl get pvc`
   - Test stable per-pod DNS (via your Headless Service `nginx`):
     - `kubectl run -i --tty --rm dns-test --image=busybox:1.28 --restart=Never -- nslookup web-0.nginx`
2. Delete pod `-0` manually. Watch it get recreated: it comes back with the exact same name (`-0`), exact same DNS name, and reattaches to the exact same PVC.


### Step 5: Test Persistent Data Survival

1. Exec into pod -0 and write a simple text file (like an index.html containing "Hello from pod 0") inside the mounted storage path.
2. Exec into pod -1 and write a different message ("Hello from pod 1").
3. Delete both pods (or scale the StatefulSet down to 0, then back up to 2).
4. Exec back into pod -0 and pod -1 and read the files again. You will see each pod kept its own data intact.
5. Test data survival across pod deletion:
   - Write a unique message into web-0 and web-1:
     - `kubectl exec web-0 -- sh -c "echo 'Hello from web-0' > /usr/share/nginx/html/index.html"`
     - `kubectl exec web-1 -- sh -c "echo 'Hello from web-1' > /usr/share/nginx/html/index.html"`
   - Delete both pods:
     - `kubectl delete pod web-0 web-1`
   - Run `kubectl get pods`
   - Read the files back & Verification: Each pod will still return its exact own message.
     - `kubectl exec web-0 -- cat /usr/share/nginx/html/index.html`
     - `kubectl exec web-1 -- cat /usr/share/nginx/html/index.html`

## Test Scaling

1. Write Data to `web-2`
   - `kubectl exec web-2 -- sh -c "echo 'Hello from web-2 - still here!' > /usr/share/nginx/html/index.html"`
   - Verify the file is written:
     - `kubectl exec web-2 -- cat /usr/share/nginx/html/index.html`
2. Scale the StatefulSet Down: Scale the replicas from `3` down to `1`
   - `kubectl scale statefulset web --replicas=1`
   - Watch the reverse-order termination : `kubectl get pods -w`
3. Verify the PVCs Are Still Intact
   - `kubectl get pvc`
   - Even though `web-1` and `web-2` are gone, `www-web-0`, `www-web-1`, and `www-web-2` should all still be listed as Bound. Kubernetes never deletes StatefulSet PVCs automatically on scale-down to protect your data.
4. Scale the StatefulSet Back Up: Scale the replicas back up to `3`
   - `kubectl scale statefulset web --replicas=3`
   - Watch the ordered startup: `kubectl get pods -w`
5. Confirm Your Data Survived
   - `kubectl exec web-2 -- cat /usr/share/nginx/html/index.html`
   - Still see `Hello from web-2 - still here!`, proving that `web-2` reattached to its exact original volume (`www-web-2`).

### Health probes / Rolling updates

1. Update `statefulset.yaml` (Probes + Resources + Rolling Update)

      ```yaml
      apiVersion: apps/v1
      kind: StatefulSet
      metadata:
        name: web
      spec:
        selector:
          matchLabels:
            app: nginx
        serviceName: "nginx"
        replicas: 3
        minReadySeconds: 10
        updateStrategy:
          type: RollingUpdate
        template:
          metadata:
            labels:
              app: nginx
          spec:
            terminationGracePeriodSeconds: 10
            containers:
            - name: nginx
              image: nginx:1.27-alpine
              ports:
              - containerPort: 80
                name: web
              resources:
                requests:
                  cpu: "100m"
                  memory: "128Mi"
                limits:
                  cpu: "250m"
                  memory: "256Mi"
              readinessProbe:
                httpGet:
                  path: /
                  port: 80
                initialDelaySeconds: 5
                periodSeconds: 5
              livenessProbe:
                httpGet:
                  path: /
                  port: 80
                initialDelaySeconds: 15
                periodSeconds: 10
              volumeMounts:
              - name: www
                mountPath: /usr/share/nginx/html
        volumeClaimTemplates:
        - metadata:
            name: www
          spec:
            accessModes: [ "ReadWriteOnce" ]
            storageClassName: "my-storage-class"
            resources:
              requests:
                storage: 100Mi
      ```

   - For a Spring Boot container, you would point `path:` to `/actuator/health` and `port:` to `8080`, and typically add a `startupProbe` with a higher `failureThreshold` so slow JVM boot times don't trigger premature liveness restarts.
2. Test the Rolling Update
   - Apply the updated manifest:
     - `kubectl apply -f statefulset.yaml`
   - Watch the rollout in real time:
     - `kubectl get pods -w`
   - check rollout progress and history:
     - `kubectl rollout status statefulset/web`
     - `kubectl rollout history statefulset/web`
3. Practice `kubectl` Debugging Commands
   - Inspect events, probes, resource limits, and volume mounts:
     - `kubectl describe pod web-0`
   - Check logs from the current container (and a previously crashed container):
     - `kubectl logs web-0`
     - Note: --previous only returns output if a container has actually crashed and restarted at least once.`kubectl logs web-0 --previous`
   - Open an interactive shell inside a running pod:
     - `kubectl exec -it web-0 -- sh`
     - Once inside, check your mounted files with `ls -la /usr/share/nginx/html` and exit with `exit`.

## Clean Up (And Notice the Safety Net)

- Delete the StatefulSet and the Headless Service, then list your PVCs.
  - `kubectl delete -f .\statefulset.yaml`
  - `kubectl delete -f .\storageclass.yaml`
  - `kubectl delete -f .\service.yaml`
- Delete the StatefulSet's PVCs:
  - `kubectl delete pvc www-web-0 www-web-1 www-web-2`
    - Delete all PVCs created by your StatefulSet using its label selector: `kubectl delete pvc -l app=nginx`
  - `kubectl get pvc`

## What Interviewers Ask About StatefulSets (L2/L3)

- **Q1:** "Why not just use a Deployment with a PVC?"
  - **Ans:** If you scale a Deployment with a ReadWriteOnce disk (like an Azure Disk) to 2 replicas on different nodes, the second pod will get stuck in Multi-Attach error because two nodes can't mount the same disk. A StatefulSet solves this by giving each replica its own dedicated disk.
- **Q2:** "What happens to data when a StatefulSet pod is deleted?"
  - **Ans:** The pod is recreated with the same index and reattaches to the existing PVC/disk—data is not lost. Even deleting the whole StatefulSet leaves the PVCs behind.
- **Q3:** "Why is a Headless Service required?"
  - **Ans:** So every pod gets its own stable DNS entry for direct peer-to-peer communication (e.g., replication and leader election), rather than routing everything through a single random load-balanced IP.
- **Q4:** Why HPA Needs Resource `requests`?
  - **Ans:** 
    - **Requests** are what the Kubernetes scheduler uses to reserve CPU/memory on a node. 
    - **Limits** are the hard ceiling (hitting CPU limit = throttling; hitting memory limit = OOMKilled).
    - Why HPA fails without `requests`: The Horizontal Pod Autoscaler (HPA) calculates utilization as a percentage:
      $$\text{Utilization \%} = \frac{\text{Current Usage (from Metrics Server)}}{\text{Requested Resource}} \times 100$$
    - If you omit `resources.requests`, there is no denominator, so HPA reports `<unknown>` for current utilization and refuses to scale.

### 1. Real-World Troubleshooting Scenarios (High Priority for L2/L3)

- **Multi-Attach Error After a Node Crash:** If a node crashes unexpectedly, Kubernetes may leave a stale `VolumeAttachment` object behind, thinking the `ReadWriteOnce` disk (e.g., an Azure Managed Disk) is still attached to the dead node. When the StatefulSet pod reschedules to a healthy node, it gets stuck with a `Multi-Attach` error. 
  - You fix it by confirming the old node is down, running `kubectl get volumeattachment`, and deleting the stale attachment (or manually detaching the disk at the cloud layer if needed).
- **Pod Stuck in `Pending`:** Usually caused by a missing/misconfigured `StorageClass`, insufficient CPU/memory on nodes, or Azure CNI running out of IP addresses in the node subnet.
- **Slow Rolling Updates:** StatefulSets update one pod at a time in reverse order by default. Know how to check rollout status (`kubectl rollout status statefulset web`) and what happens if one pod fails its readiness probe (the rollout halts to protect the cluster).
- **Orphaned Disks / Cost Management:** Deleting or scaling down a StatefulSet leaves PVCs behind. On Azure, that means you keep paying for detached Managed Disks until you explicitly delete the PVCs.

### 2. Core AKS Concepts to Pair With This Lab

- **Identity & Security:** 
  - How **Kubelet Identity** pulls images from ACR without passwords (`--attach-acr`).
  - How **Microsoft Entra Workload ID** lets pods authenticate to Azure services.
  - How the **Azure Key Vault Provider for Secrets Store CSI Driver** injects secrets into pods instead of storing them in plain YAML.
- **Networking:** Difference between **Kubenet** and **Azure CNI** (and **Azure CNI Powered by Cilium**), plus **ClusterIP** vs. **NodePort** vs. **Headless Service** vs. **Ingress Controller**.
- **Upgrades & Maintenance:** How `cordon`, `drain`, and `uncordon` work during node upgrades, and how a **Pod Disruption Budget (PDB)** prevents too many replicas from being evicted at once.
- **Health Probes:** Difference between **Liveness**, **Readiness**, and **Startup** probes—especially for Java/Spring Boot apps that take longer to boot.
