# [Kubernetes API](https://kubernetes.io/docs/concepts/overview/kubernetes-api/#api-groups-and-versioning)

1. The [Kubernetes API](https://kubernetes.io/docs/reference/kubernetes-api/) lets you query and manipulate the state of objects in Kubernetes.
2. Each Kubernetes cluster publishes the specification of the APIs that the cluster serves. There are two mechanisms that Kubernetes uses to publish these API specifications:
   1. [The Discovery API provides](https://kubernetes.io/docs/concepts/overview/kubernetes-api/#discovery-api) information about the Kubernetes APIs: API names, resources, versions, and supported operations. It does not detail specific schema for the resources.
   2. The [Kubernetes OpenAPI Document](https://kubernetes.io/docs/concepts/overview/kubernetes-api/#openapi-interface-definition) provides (full) [OpenAPI v2.0 and 3.0 schemas](https://openapis.org/) for all Kubernetes API endpoints. 
3. Kubernetes stores the serialized state of objects by writing them into etcd.
4. Kubernetes implements [API groups](https://kubernetes.io/docs/reference/using-api/#api-groups) that can be [enabled or disabled](https://kubernetes.io/docs/reference/using-api/#enabling-or-disabling). Versioning is done at the API level rather than at the resource or field level to ensure that the API presents a clear, consistent view of system resources and behavior, and to enable controlling access to end-of-life and/or experimental APIs.
5. [Controlling Access to the Kubernetes API](https://kubernetes.io/docs/concepts/security/controlling-access/) describes how clients can authenticate to the Kubernetes API server, and how their requests are authorized.
6. [API deprecation policy](https://kubernetes.io/docs/reference/deprecation-policy/)
