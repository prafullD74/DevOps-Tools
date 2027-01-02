# [Workload Management](https://kubernetes.io/docs/concepts/workloads/controllers/)

- Use Kubernetes API to create a workload object that represents a higher abstraction level than a Pod, and then the Kubernetes control plane automatically manages Pod objects on your behalf, based on the specification for the workload object you defined.

### [Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)

1. A Deployment manages a set of Pods to run an application workload, usually one that doesn't maintain state.
2. Deployment is a good fit for managing a stateless application workload on your cluster.
3. [Rolling Update Deployment](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#rolling-update-deployment)
   - The Deployment updates Pods in a rolling update fashion (gradually scale down the old ReplicaSets and scale up the new one) when `.spec.strategy.type==RollingUpdate`. You can specify `maxUnavailable` and `maxSurge` to control the rolling update process.
   - [Max Unavailable]() specifies the maximum number of Pods that can be unavailable during the update process. The value cannot be 0 if `.spec.strategy.rollingUpdate.maxSurge` is 0. The default value is 25%.
   - [Max Surge]() specifies the maximum number of Pods that can be created over the desired number of Pods. The value cannot be 0 if `maxUnavailabl`e` is 0. The default value is 25%.

### [StatefulSets](https://kubernetes.io/docs/concepts/workloads/controllers/statefulset/)

1. A StatefulSet runs a group of Pods, and maintains a sticky identity for each of those Pods. This is useful for managing applications that need persistent storage or a stable, unique network identity. StatefulSet is the workload API object used to manage stateful applications.
2. Stateless vs Stateful:
   - **Stateless**: Does not store data or session information locally; every request can be handled independently by any instance.
   - **Stateful**: Maintains persistent data or session information; each instance retains its identity or state across restarts.
3. To create a Kubernetes StorageClass for 100 MB storage, Important point: StorageClass defines how storage is provisioned; PVC (PersistentVolumeClaim) requests how much storage is needed. 

    | Kubernetes resource |	Purpose |
    |---|---|
    | StorageClass | Defines storage provisioning |
    | PersistentVolume (PV)| Represents actual storage |
    |PersistentVolumeClaim (PVC) | Requests storage capacity |

   1. Create StorageClass (storageclass.yaml)
      - Check default `standard` StorageClass if its provisioner is available, for local Kind cluster. `kubectl get storageclass`
   2. Create PVC (pvc.yaml)
   3. Apply the PVC `kubectl apply -f pvc.yaml`
   4. Verify `kubectl get pvc` or `kubectl describe pvc my-pvc`
   5. Create a Pod that uses the new PVC and .
      - Apply the Pod: `kubectl apply -f .\pod.yaml`
      - Verify PVC and Pod status:
        - `kubectl get pods`
        - `kubectl get pvc`
        - `kubectl get pv`
   6. Test persistent storage
      - Write a test file inside the mounted directory: `kubectl exec pvc-test-pod -- sh -c "echo Hello Kubernetes > /usr/share/nginx/html/test.txt"`
      - Read it: `kubectl exec pvc-test-pod -- cat /usr/share/nginx/html/test.txt`
   7. For troubleshooting
      - `kubectl describe pod pvc-test-pod`
      - `kubectl describe pvc my-pvc`
      - `kubectl get storageclass -o yaml`

> For production use, the Kubernetes project recommends using the `ReadWriteOncePod` access mode instead of `ReadWriteOnce`.

### [DaemonSet](https://kubernetes.io/docs/concepts/workloads/controllers/daemonset/)

1. Ensures a copy of a Pod is running across a set of nodes in a cluster. Used to deploy system daemons such as log collectors and monitoring agents that typically must run on every Node.
2. Some typical uses of a DaemonSet are:
   - running a cluster storage daemon on every node
   - running a logs collection daemon on every node
   - running a node monitoring daemon on every node
3. Testing [daemonset.yaml](https://github.com/prafullD74/DevOps-Tools/blob/main/Kubernetes/K8s-Local-Lab/daemonset.yaml)
   1. Run `daemonset.yaml` file describes a DaemonSet that runs the fluentd-elasticsearch Docker image.
   2. Check whether Kubernetes can parse the file: `kubectl apply --dry-run=client -f .\daemonset.yaml`
   3. Apply the DaemonSet: `kubectl apply -f .\daemonset.yaml`
   4. `kubectl get daemonset -n kube-system`
   5. `kubectl get pods -n kube-system -o wide`
   6. Check DaemonSet details: `kubectl describe daemonset fluentd-elasticsearch -n kube-system`
   7. Check Fluentd logs: `kubectl logs -n kube-system daemonset/fluentd-elasticsearch`
   8. Check which node is running Fluentd: `kubectl get pods -n kube-system -l name=fluentd-elasticsearch -o wide`
   9. Delete the DaemonSet: `kubectl delete -f .\daemonset.yaml`
4. A Pod Template in a DaemonSet must have a `RestartPolicy` equal to `Always`.
5. Running Pods on select Nodes
   - Specify a `.spec.template.spec.nodeSelector`, then the DaemonSet controller will create Pods on nodes which match that [node selector](https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/).
   - Specify a `.spec.template.spec.affinity`, then DaemonSet controller will create Pods on nodes which match that [node affinity](https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/). 
   - If you do not specify either, then the DaemonSet controller will create Pods on all nodes.
