# [Learn how to containerize Node.js web applications](https://snyk.io/blog/10-best-practices-to-containerize-nodejs-web-applications-with-docker/)

## 1. Use explicit and deterministic Docker base image tags

1. Docker images are always referenced by tags, and when you don’t specify a tag the default, `:latest` tag is used.
2. Shortcomings of building based on the default `node` image - Two downsides :
   - bigger image means a bigger download size and increasing the storage requirement means more time to download and re-build the image.
   - security vulnerabilities
3. building better Docker images are:
   1. Use small Docker images — this will translate to a smaller software footprint on the Docker image reducing the potential vulnerability vectors, and a smaller size, which will speed up the image build process
   2. Use the [Docker image digest](https://docs.docker.com/dhi/explore/security-concepts/digests/#what-are-docker-image-digests) is a unique, cryptographic identifier (SHA-256 hash) representing the content of a Docker image. A digest is immutable and ensures that the exact same image is pulled every time. This guarantees consistency across different environments and deployments.
      - To view the image digest of a Docker image `docker buildx imagetools inspect <image-name>:<tag>`.

        ```powershell
        docker buildx imagetools inspect node:22-trixie
        ```

      - Find the SHA256 hash is by running the following command:

        ```powershell
        docker images --digests
        ```

## 2. Install only production dependencies in the Node.js Docker image

1. A software dependency is a code library or package that is reused in a new piece of software. 
   - Direct: Libraries or packages your code calls directly.
   - Transitive: Libraries or packages your dependencies call. These are dependencies of dependencies. 
2. Dependency managers like [Node Package Manager (NPM)](https://www.npmjs.com/package/npm) for Node.js and [Maven](https://maven.apache.org/) for Java have made it feasible to work with smaller packages. By using pre-built software dependencies, developers can deliver software faster and on shorter release cycles.
3. Dependency management is hard. Transitive dependencies can have multiple links, or even circular dependencies. Updating one dependency can potentially break the entire chain, leaving you in dependency hell.
4. Software composition analysis (SCA) is an application security testing approach for tracking and analyzing software components. [Snyk](https://snyk.io/platform/) covers all aspects of application security. Developers use Snyk tools to continually secure development pipelines from within CI/CD tools. Fixing security issues at the development stage before code is anywhere near production is by far the safest and cheapest option.
5. [Vulnerability database](https://security.snyk.io/). Snyk Open Source is a SCA tool that automatically detects and monitors dependencies throughout the development lifecycle. 

## 3. Optimize Node.js tooling for production

When you build your Node.js Docker image for production, then `NODE_ENV` environment variable is set to `production`. So [`NODE_ENV=production`](https://nodejs.org/learn/getting-started/nodejs-the-difference-between-development-and-production) npm will not install modules listed in `devDependencies`.

## 4. Don’t run containers as root

The official `node` Docker image, as well as its variants like `alpine`, include a least-privileged user of the same name: `node`. The `USER` Dockerfile directive only ensures that the process is owned by the `node` user. What about all the files we copied earlier with the `COPY` instruction? They are owned by root. That’s how Docker works by default.

## 5. Safely terminate Node.js Docker web applications

1. An orchestration engine, such as Docker Swarm, Kubernetes, or even just the Docker engine itself, needs a way to send signals to the process in the container. Mostly, these are signals to terminate an application, such as `SIGTERM` and `SIGKILL`.
2. Using the JSON array notation, such as: `CMD [“npm”, “start”]`. Any signals sent to the container are directly sent to the process. The process may run indirectly, and if that happens then it’s not always guaranteed that it will receive these signals.
3. `CMD ["node", "server.js"]` Invoking the node process directly, ensuring that it receives all of the signals sent to it, without it being wrapped in a shell interpreter.
   - “Node.js was not designed to run as `PID 1` which leads to unexpected behaviour when running inside of Docker. For example, a Node.js process running as `PID 1` will not respond to SIGINT (CTRL-C) and similar signals”.
   - The Linux kernel treats processes that run as process ID 1 (PID) differently than any other process ID.
4. So use a tool that will act like an `init` process, in that it is invoked with `PID 1`, then spawns our Node.js application as another process whilst ensuring that all signals are proxied to that Node.js process. 
5. [`CMD ["dumb-init", "node", "server.js"]`] placed the `dumb-init` package install right after the image declaration.
6. `ENTRYPOINT` to set `dumb-init` and provide it the Node.js process to run as a command-line argument.

    ```dockerfile
    ENTRYPOINT ["/usr/bin/dumb-init", "--"]
    CMD ["node", "server.js"]
    ```

7. Good to know: `docker kill` and `docker stop` commands only send signals to the container process with `PID 1`. If you’re running a shell script that runs your Node.js application, then take note that a shell instance—such as `/bin/sh`, for example—doesn’t forward signals to child processes, which means your app will never get a `SIGTERM`.

## 6. Graceful shutdown for your Node.js web applications

When a Node.js application receives an interrupt signal, also known as `SIGINT`, or `CTRL+C`, it will cause an abrupt process kill, unless any event handlers were set of course to handle it in a different behavior. This means that connected clients to a web application will be immediately disconnected. Now, imagine hundreds of Node.js web containers orchestrated by Kubernetes, going up and down as needs arise to scale or manage errors. Not the greatest user experience.

- To provide a better experience, we can do the following:
  1. **Set an event handler for the various termination signals** like `SIGINT` and `SIGTERM`.
  2. The handler waits for clean up operations like database connections, ongoing HTTP requests and others.
  3. The handler then terminates the Node.js process.
- Specifically with [Fastify](https://security.snyk.io/package/npm/fastify-plugin), on `fastify.close()` which returns a promise that we will await, and Fastify will also take care to respond to every new connection with the HTTP status code 503 to signal that the application is unavailable.

## 7. Find and fix security vulnerabilities in your Node.js docker image

```powershell
npm install -g snyk
snyk auth
snyk container test node:20.9.0-bullseye-slim --file=Dockerfile
```

1. Fixing Docker image vulnerabilities
   - One effective and quick way to keep up with secure software in your Docker image is to rebuild the Docker image. Manage your own base image with up-to-date software from Debian.
   - In our Dockerfile we can do this as follows: `RUN apt-get update && apt-get upgrade -y`
2. If you are managing your Docker images in a registry, such as Docker Hub or Artifactory, you can easily import them into Snyk so that the platform finds these vulnerabilities for you. This will also give you recommendation advice in the Snyk UI as well as monitoring your Docker images on an ongoing basis for newly discovered security vulnerabilities.
3. Use the Snyk CLI in your CI automation. The CLI is very flexible and that’s exactly why we created it—so you can apply it to any custom workflows you have. We also have [Snyk for GitHub Actions](https://snyk.io/blog/see-snyk-and-github-in-action-at-github-universe/), if you fancy those.

## 8. Use multi-stage builds

1. Prevent sensitive information leak
   - Maintain private npm packages, probably needed to find some way to make that secret `NPM_TOKEN` available to the npm install.
   - now the `.npmrc` file is available in a different layer of the Docker image. If this Docker image is public, or someone is able to access it somehow, then your token is compromised.
   - Pass arguments into the build process `$ docker build . -t nodejs-tutorial --build-arg NPM_TOKEN=1234`. Build arguments passed like that to Docker are kept in the history log.
2. Multi-stage builds for Node.js Docker images
   - Principle in software development of Separation of Concerns. 
   - First stage : One `build` image use to build everything that we need for the Node.js application to run, means installing npm packages, and compiling native npm modules if necessary. 
   - Second stage : will be the production Docker image. `COPY` directive that copies the `node_modules/` folder from the build Docker image into this new production base image.

      ```YML
      __# --------------> The build image__
      FROM node:latest AS build
      RUN apt-get update && apt-get install -y --no-install-recommends dumb-init
      ARG NPM_TOKEN
      WORKDIR /usr/src/app
      COPY package*.json /usr/src/app/
      RUN echo "//registry.npmjs.org/:_authToken=$NPM_TOKEN" > .npmrc && \
        npm ci --only=production && \
        rm -f .npmrc

      __# --------------> The production image__
      FROM node:20.9.0-bullseye-slim

      ENV NODE_ENV production
      COPY --from=build /usr/bin/dumb-init /usr/bin/dumb-init
      USER node
      WORKDIR /usr/src/app
      COPY --chown=node:node --from=build /usr/src/app/node_modules /usr/src/app/node_modules
      COPY --chown=node:node . /usr/src/app
      CMD ["dumb-init", "node", "server.js"]
      ```

## 9. Keeping unnecessary files out of your Node.js Docker images

1. Like `.gitignore` file to avoid polluting the git repository with unnecessary files, and potentially sensitive files, same applies to Docker images.
2. Docker has a `.dockerignore` which will ensure it skips sending any glob pattern matches inside it to the Docker daemon. Here is a list of files to give you an idea of what you might be putting into your Docker image that we’d ideally want to avoid:- `.dockerignore`- `node_modules`- `npm-debug.log`- `Dockerfile`- .`git`- `.gitignore`

## 10. Mounting secrets into the Docker build image

1. `.dockerignore` file:

    ```txt
    .dockerignore
    node_modules
    npm-debug.log
    Dockerfile
    .git
    .gitignore
    .npmrc
    ```

2. Docker supports a relatively new capability referred to as Docker secrets
   - When we run the `docker build` command we will specify command line arguments that define a new secret ID and reference a file as the source of the secret. `$ docker build . -t nodejs-tutorial --secret id=npmrc,src=.npmrc`
   - In the Dockerfile, we will add flags to the `RUN` directive to install the production npm, which mounts the file referred by the secret ID into the target location—the local directory `.npmrc` file which is where we want it available.
   - The `.npmrc` file is mounted as a secret and is never copied into the Docker image.
   - Lastly, let’s not forget to add the `.npmrc` file to the contents of the `.dockerignore` file so it doesn’t make it into the image at all, for either the build nor production images.

