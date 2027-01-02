# [Networking]()

## Services, Load Balancing, and Networking

1. [Service](https://kubernetes.io/docs/concepts/services-networking/service/) - expose an application behind a single outward-facing endpoint
   - The Service API lets you provide a stable (long lived) IP address or hostname for a service implemented by one or more backend pods
2. [Ingress](https://kubernetes.io/docs/concepts/services-networking/ingress/) - protocol-aware HTTP/HTTPS routing using URIs, hostnames, and paths
3. [Gateway API](https://kubernetes.io/docs/concepts/services-networking/gateway/) - dynamic infrastructure provisioning and advanced traffic routing
   - The Gateway API (or its predecessor, Ingress) allows you to make Services accessible to clients that are outside the cluster.
4. [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/) - control traffic flow at the IP address or port level (OSI layer 3 or 4)
   - NetworkPolicy is a built-in Kubernetes API that allows you to control traffic between pods, or between pods and the outside world.
5. [DNS for Services and Pods](https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/) - discover services within your cluster using DNS
6. [Connecting Applications with Services](https://kubernetes.io/docs/tutorials/services/connect-applications-service/)

### Kubernetes network model

- Each [pod](https://kubernetes.io/docs/concepts/workloads/pods/) in a cluster gets its own unique cluster-wide IP address.
- The pod network (also called a cluster network) handles communication between pods.
- The pod network itself is managed by a [pod network implementation](https://kubernetes.io/docs/concepts/cluster-administration/addons/#networking-and-network-policy). On Linux, most container runtimes use the Container Networking Interface (CNI) to interact with the pod network implementation, so these implementations are often called CNI plugins.
