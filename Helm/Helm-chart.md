# [Helm Charts](https://helm.sh/docs/chart_template_guide/subcharts_and_globals/)

- [Helm](https://helm.sh/docs/topics/charts/) uses a packaging format called charts. A chart is a collection of files that describe a related set of Kubernetes resources. 
- Helm Charts—the package manager for Kubernetes! Think of Helm just like Terraform modules, except for Kubernetes YAML files: instead of copy-pasting `deployment.yaml`, `service.yaml`, and `config.yaml` for Dev, QA, and Prod, you create one **reusable Helm Chart** and swap values using `values.yaml`.
- A Helm package that contains information sufficient for installing a set of Kubernetes resources into a Kubernetes cluster.
