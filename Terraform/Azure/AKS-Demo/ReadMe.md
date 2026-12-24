#  [Azure Kubernetes Service](https://learn.microsoft.com/en-us/azure/aks/)

## Step 1: Provision AKS + Connect It to acrprafull963 via Terraform

1. Official Doc: [azurerm_kubernetes_cluster](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/kubernetes_cluster)
2. [Use a system-assigned managed identity in Azure Kubernetes Service (AKS)](https://learn.microsoft.com/en-us/azure/aks/system-assigned-managed-identity?pivots=terraform)
3. After applying the Terraform configuration, you can verify the deployment using the [`az aks show`](https://learn.microsoft.com/en-us/cli/azure/aks#az_aks_show) command.
   - `az aks show --name <cluster-name> --resource-group <resource-group> --query identity.type --output tsv`
4. To confirm which 2-vCPU VM SKU is open for your AKS node pool `az vm list-skus -l centralindia --zone --size Standard_B2s -o table`
5. List only the VM families in centralindia where your quota limit is greater than 0 (or check southindia / eastus as well):
   1. Step 1: Find Which VM Families Actually Have Available vCPU Quota (Check which VM families have available vCPUs in centralindia) : `az vm list-usage --location centralindia --query "[?to_number(limit) > to_number('0')].{Family:localName, Current:currentValue, Limit:limit}" -o table`
6. Update `vm_size` (and `location` if needed)
   - Change `vm_size = "Standard_"` base one avalibale VM SKU.
   - Add `zones = ["2"]` so Azure doesn't accidentally place the node in restricted Zone.

## Step 2: Connect kubectl to Your AKS Cluster

1. Check if kubectl is installed: `kubectl version --client`
   - If not, install it via `az aks install-cli` or `choco install kubernetes-cli`.
2. Download the cluster credentials into `~/.kube/config`.
   - Get access credentials for a managed Kubernetes cluster using [`az aks get-credentials`](https://learn.microsoft.com/en-us/cli/azure/aks?view=azure-cli-latest#az-aks-get-credentials)
   - Example `az aks get-credentials --resource-group rg-aks-demo --name aks-practice-demo-1 --overwrite-existing`
3. Verify your worker node is Ready `kubectl get nodes`

## Step 3: Write Kubernetes Manifests (deployment.yaml & service.yaml)

1. Official Docs: [Kubernetes Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/) | [Kubernetes Services](https://kubernetes.io/docs/concepts/services-networking/service/)
2. Create 2 Small YAML Files:
   1. `deployment.yaml` (`kind: Deployment`):
   2. `service.yaml` (`kind: Service`):
3. Apply & Inspect:
   1. `kubectl apply -f deployment.yaml`
   2. `kubectl apply -f service.yaml`
   3. `kubectl get pods`
   4. `kubectl get svc`
4. Test Kubernetes Self-Healing (ReplicaSet auto-recovery):
   1. `kubectl delete pod <python-deployment-..>`
   2. `kubectl get pods`
5. Test Zero-Downtime Scaling:
   1. `kubectl scale deployment python-deployment --replicas=3`
   2. `kubectl get pods`

## Step 4: Tear Down Immediately 

1. `terraform destroy -auto-approve`

## Interview Questions

- **Q1:** Which principal_id pulls container images in AKS—the cluster's `identity[0].principal_id` or `kubelet_identity[0].object_id`?
  - **Ans:** `azurerm_kubernetes_cluster.<name>.kubelet_identity[0].object_id`! The worker node's kubelet identity is what actually pulls images from ACR—assigning AcrPull to the control plane identity instead causes ImagePullBackOff errors!
