# [10 Docker security best practices](https://snyk.io/blog/10-docker-image-security-best-practices/)

1. Prefer minimal base images
   - Principle should always be to only include the absolute minimum that your application requires to run.
   - The best practice is to take advantage of multi-stage builds
   - Using specialized container distributions such as the distroless images from Google, or Alpine Linux, which is much smaller by default.
2. Least privileged user
   - Create a dedicated user and a dedicated group in the Docker image for the application
   - use the `USER` directive in the Dockerfile to ensure the container runs the application with the least privileged access possible.
   - The [USER](https://docs.docker.com/reference/dockerfile/#user) instruction sets the user name (or UID) and optionally the user group (or GID) to use as the default user and group for the remainder of the current stage. The specified user is used for RUN instructions and at runtime runs the relevant ENTRYPOINT and CMD commands.
3. Sign and verify images to mitigate MITM attacks
   - [Docker Content Trust (DCT)](https://docs.docker.com/engine/security/trust/#about-docker-content-trust-dct) provides the ability to use digital signatures for data sent to and received from remote Docker registries. These signatures allow client-side or runtime verification of the integrity and publisher of specific image tags. **Through DCT, image publishers can sign their images and image consumers can ensure that the images they pull are signed**.
     - Signing your container image with DCT is simple: just set the environment variable `DOCKER_CONTENT_TRUST=1`, and when you push your image to DockerHub or any other Notary-enabled image registry, Docker will take care of applying the signature and storing it with the image tag
   - [SigStore](https://www.sigstore.dev/) project, including its [cosign](https://github.com/sigstore/cosign) tool, implements simple signing, storage, and verification of artifacts.
     - [Sigstore](https://docs.sigstore.dev/about/overview/) is an open source project for improving software supply chain security. The Sigstore framework and tooling empowers software developers and consumers to securely sign and verify software artifacts such as release files, container images, binaries, software bills of materials (SBOMs), and more. [How to use Sigstore](https://docs.sigstore.dev/about/overview/#how-to-use-sigstore)
     - [Cosign](https://docs.sigstore.dev/quickstart/quickstart-cosign/) is a command line utility that is used to sign software artifacts and verify signatures using Sigstore.
     - [Fulcio](https://docs.sigstore.dev/certificate_authority/overview/) is a free code signing Certificate Authority, built to make short-lived certificates available to anyone. Based on an OpenID Connect email address, Fulcio signs X.509 certificates valid for 10 minutes.
   - [Connaisseur](https://sse-secure-systems.github.io/connaisseur/latest/) ensures integrity and provenance of container images in a Kubernetes cluster. To do so, it intercepts resource creation or update requests sent to the Kubernetes cluster, identifies all container images and verifies their signatures against pre-configured public keys. Based on the result, it either accepts or denies those requests. Connaisseur is developed under three core values: Security, Usability, Compatibility. 
4. FIND, FIX AND MONITOR FOR OPEN SOURCE VULNERABILITIES
5. DON’T LEAK SENSITIVE INFORMATION TO DOCKER IMAGES
   - Using multi-stage builds: Ensure you use multi-stage builds so that the container image built for production is free of development assets and any secrets or tokens.
   - Use a [BuildKit](https://docs.docker.com/build/buildkit/) feature in Docker for managing secrets to mount sensitive files without caching them.
6. Use fixed tags for immutability
7. Use COPY instead of ADD
   - COPY — copies local files recursively, given explicit source and destination files or directories. With COPY, you must declare the locations.
   - ADD — copies local files recursively, implicitly creates the destination directory when it doesn’t exist, and accepts archives as local or remote URLs as its source, which it expands or downloads respectively into the destination directory.
8. Use metadata labels
9. Use multi-stage build for small and secure docker images
   - Golang is a great example. To build a Golang application, you need the Go compiler. The compiler produces an executable that runs on any operating system, without dependencies, including scratch images.
   - First image—a very big image size, bundled with many dependencies that are used in order to build your app and run tests.
   - Second image—a very thin image in terms of size and number of libraries, with only a copy of the artifacts required to run the app in production.
10. Use a linter
    - Adopt the use of a linter to avoid common mistakes and establish best practice guidelines that engineers can follow in an automated way. This is a helpful docker security scanning task to statically analyze Dockerfile security issues.
    - One such linter is [hadolint](https://github.com/hadolint/hadolint). It parses a Dockerfile and shows a warning for any errors that do not match its best practice rules.
    - Hadolint is even more powerful when it is used inside an [integrated development environment (IDE)](https://marketplace.visualstudio.com/items?itemName=exiasr.hadolint). 
    - [dockle](https://github.com/goodwithtech/dockle) to ensure the Dockerfile has secure configuration.
