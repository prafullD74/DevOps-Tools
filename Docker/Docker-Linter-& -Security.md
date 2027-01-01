## Docker Linter & Security Overview

1. [Dockle](https://github.com/goodwithtech/dockle)
2. [Hadolint](https://hadolint.github.io/hadolint/)
3. [Docker Scout](https://docs.docker.com/scout/)

---

## 1. [Dockle](https://github.com/goodwithtech/dockle)

- A Docker image is a recipe for running a containerized process.
- **Dockle** is a Container Image Linter for Security—helping build best-practice Docker images, and easy to start.
- **Note:** Dockle is primarily a container image configuration and security best-practice linter. It is not a replacement for CVE vulnerability scanners such as Trivy or Docker Scout.

### [Lint Your Dockerfiles with Dockle for Security](https://taverne-tech.com/en/blog/lint-dockerfiles-with-dockle/)

1. Dockle is used to verify that your Dockerfiles follow security best practices. Dockle checks how your image is built: root user, exposed secrets, incorrect permissions, etc.
2. Dockle is a linting tool developed by Aqua Security that analyzes your Docker images to detect configuration issues and verify compliance with CIS standards (Center for Internet Security).
3. **What is CIS?** The CIS Docker Benchmark is a set of 100+ globally recognized security rules for securing your Docker containers. Dockle automates their verification.
4. Dockle is primarily a container image configuration and security best-practice linter. It is not a replacement for CVE vulnerability scanners such as Trivy.

#### Risks of Poor Configuration
A Docker image can be free of CVE vulnerabilities but still have major security flaws:
1. ❌ Running as root: If the container is compromised, the attacker has full privileges
2. ❌ Secrets in the image: Tokens, passwords visible in layers
3. ❌ Overly broad permissions: Files with dangerous setuid/setgid
4. ❌ Missing healthcheck: Impossible to detect a failing container
5. ❌ `latest` tags: Non-reproducible builds

#### Dockle's Advantages
1. ✅ Complete CIS verification: Compliance with industry standards
2. ✅ Easy to use: One command to check everything
3. ✅ Fast: Analysis in seconds
4. ✅ Actionable recommendations: Specific advice to fix issues
5. ✅ CI/CD integration: Compatible with all pipelines
6. ✅ Open-source: Free and well-maintained

#### Main CIS Checks

| CODE | DESCRIPTION | ❌ Problem | ✅ Solution |
|---|---|---|---|
| CIS-DI-0001 | Create a Non-Root User | No USER defined = running as root | `# Create a non-root user`<br>`RUN addgroup -g 1000 nodeapp && adduser -u 1000 -G nodeapp -s /bin/sh -D nodeapp`<br>`WORKDIR /app`<br>`COPY --chown=nodeapp:nodeapp . .`<br>`# Switch to non-root user`<br>`USER nodeapp` |
| CIS-DI-0005 | Docker Content Trust | Unsigned images | Use SHA256 digests instead of tags |
| CIS-DI-0006 | Add a HEALTHCHECK | No healthcheck | Add the required Healthcheck |
| CIS-DI-0008 | Remove setuid/setgid<br>**What is setuid/setgid?**<br>These are special permissions that allow a file to run with the privileges of its owner (often root). If an attacker compromises your container, these files become backdoors to gain root privileges. | Files with dangerous setuid/setgid permissions. | Remove unnecessary setuid/setgid bits |
| DKL-DI-0006 | Avoid `latest` Tags | `FROM node:latest` # Unfixed version | `FROM node:18.19.0-alpine3.19` # Specific version |

### Hands-On: Running Dockle

- Pull the Dockle image:
  ```powershell
  docker pull goodwithtech/dockle:latest
  ```
- To scan the image on your host machine, you need to mount `docker.sock`:
  ```powershell
  docker.sock`. `$ docker run --rm -v /var/run/docker.sock:/var/run/docker.sock ...
  ```
- Scan the image
  ```powershell
  docker run --rm -v /var/run/docker.sock:/var/run/docker.sock goodwithtech/dockle:latest nginx:latest
  ```
  - Command explanation:
      - `docker run` Runs Dockle
      - `--rm` Removes Dockle container after execution
      - `-v` Mounts Docker socket
      - `/var/run/docker.sock` Allows Dockle to access Docker engine
      - `goodwithtech/dockle:latest` Dockle scanner image

### Understanding Dockle scan results. Dockle reports different security and best-practice findings: 

| Level | Meaning | 
|---|---|
| FATAL | Serious image configuration issue | 
| WARN | Potential security or best-practice concern |
| INFO | Informational recommendation |
| PASS | Check passed | 
| SKIP | Check not applicable |

Reference: [Checkpoint Details](https://github.com/goodwithtech/dockle/blob/master/CHECKPOINT.md)

## 2. [Docker Scout](https://docs.docker.com/scout/)

1. Docker Scout analyzes image contents and generates a detailed report of packages and vulnerabilities that it detects.\
2. Use `docker scout` to scan any Docker image for security vulnerabilities before using it or deploying it to Azure Container Registry (ACR).
3. Docker Scout can analyze container images and identify:
   - OS package vulnerabilities.
   - Application dependency vulnerabilities.
   - Critical, High, Medium and Low severity CVEs.
   - Vulnerable packages and available fixes.
   - Base image security issues.

### Hands-On: Running Docker Scout

- Check Docker Scout installation:
  ```powershell
  docker scout version
  ```
- Scan a local image:
  - Pull the image `docker pull nginx:latest`
  - Scan the image `docker scout quickview nginx:latest`
  - Get detailed vulnerability information `docker scout cves nginx:latest`
  - Scan only critical and high vulnerabilities
    - `docker scout cves --only-severity critical,high nginx:latest`
- Scan images directly from a registry
  - `docker scout cves registry://nginx:latest`
  - scan images from Azure Container Registry:
    - `docker scout cves registry://myacr.azurecr.io/myapp:v1`

### Useful Docker Scout commands

| Command | Purpose |
|---|---|
| docker scout quickview IMAGE | Quick vulnerability summary |
| docker scout cves IMAGE | Detailed CVE report |
| docker scout recommendations IMAGE | Base image update recommendations |
| docker scout sbom IMAGE | Software Bill of Materials |
| docker scout compare IMAGE | Compare image versions |

## 3. Other Image-Scanning Tools Worth Learning

- Trivy: Excellent for scanning container images, filesystems, IaC, and Kubernetes configurations.
  - `trivy image nginx:latest`
- Grype: Scans container images and SBOMs for known vulnerabilities.
  - `grype nginx:latest`
- [Clair](https://github.com/quay/clair) is an open source project for the static analysis of vulnerabilities in application containers (currently including OCI and docker). [Clair](https://quay.github.io/clair/whatis.html)

DevOps interview preparation: Learn Docker Scout first, then Trivy. Both are useful tools to understand image security in a CI/CD pipeline.
