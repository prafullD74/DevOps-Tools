# [POD]()

## [Pod Lifecycle](https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/#restart-policy)

1. Pod [phase](https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/#pod-phase) >> Pending, Running, Succeeded, Failed & Unknown.
2. Pods are only scheduled once in their lifetime; assigning a Pod to a specific node is called binding, and the process of selecting which node to use is called scheduling. 
3. [probes](https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/#container-probes) >> continuously monitor the health of containers in a Pod.
   - A probe is a diagnostic performed periodically by the kubelet on a container. 
   - To perform a diagnostic, the kubelet either executes code within the container or makes a network request.
   - [Types of probe](https://kubernetes.io/docs/concepts/workloads/pods/probes/#types-of-probe)
     - [Startup probe](https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/#startup-probe): verify whether the application within a container is started.
     - [Liveness probe](https://kubernetes.io/docs/concepts/workloads/pods/probes/#liveness-probe): determine when to restart a container. ( used to detect application deadlocks, crashes, or unresponsive states that cannot be self-recovered, to recover from application failures). If a liveness probe fails, Kubernetes will restart the container to restore functionality.
     - [Readiness probe](https://kubernetes.io/docs/concepts/workloads/pods/probes/#readiness-probe): determine when a container is ready to accept traffic.
   - [When to use each probe](https://kubernetes.io/docs/concepts/workloads/pods/probes/#when-to-use-each-probe)
     - Startup probes are useful for Pods that have **containers that take a long time to come into service**.
     - Use [liveness probes](https://spacelift.io/blog/kubernetes-liveness-probe) when a container's application is in a broken state and cannot recover until it is restarted — meaning the pod is running, but the application is not functional.
     - To start sending traffic to a Pod only when a probe succeeds, specify a readiness probe. The liveness probe passes when the app itself is healthy, but the readiness probe additionally checks that each required back-end service is available.
   - Four different ways to check a container using a probe.
     - exec
     - grpc
     - httpGet
     - tcpSocket
   - [Configure Liveness, Readiness and Startup Probes](https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/)
4. Use [container lifecycle hooks](https://kubernetes.io/docs/concepts/containers/container-lifecycle-hooks/) to trigger events to run at certain points in a container's lifecycle.
5. [How Pods handle problems with containers](https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/#container-restarts) : `CrashLoopBackOff` can be caused by issues like the following: & To investigate the root cause of a `CrashLoopBackOff` issue, 
6. The `restartPolicy` for a Pod applies to app containers in the Pod and to regular [`init containers`](https://kubernetes.io/docs/concepts/workloads/pods/init-containers/). [Sidecar containers](https://kubernetes.io/docs/concepts/workloads/pods/sidecar-containers/) ignore the Pod-level `restartPolicy` field: in Kubernetes, a sidecar is defined as an entry inside `initContainers` that has its container-level `restartPolicy` set to `Always`.
