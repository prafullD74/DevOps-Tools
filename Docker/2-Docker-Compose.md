# Docker Multi-Stage Builds & Docker Compose! 

1. [Part 1: Docker Multi-Stage Builds (Optimizing Image Size & Security)](#part-1-docker-multi-stage-builds-optimizing-image-size--security)
2. [Part 2: Docker Compose (Running Multi-Container Apps Locally)](#part-2-docker-compose-running-multi-container-apps-locally)
3. [Interview Question](#interview-question)

## Part 1: Docker Multi-Stage Builds (Optimizing Image Size & Security)

1. Official Doc: [Multi-stage builds | Docker Docs](https://docs.docker.com/build/building/multi-stage/)
   - Each `FROM` instruction can use a different base, and each of them begins a new stage of the build. 
2. **The Real-World Problem:** When building a Node.js, Go, or .NET app, you need heavy compilers/SDKs (node:20, ~1.1 GB) to build the code, but you don't want those compilers in production. How do you shrink the final image and reduce security vulnerabilities?
3. How Multi-Stage Builds Work:
   1. Stage 1 (`builder`): Start with a full SDK image (e.g., `FROM node:20-alpine` AS builder), copy your source code, and compile/build your static assets into a `/dist` or `/build` folder.
   2. Stage 2 (Final Runtime): Start a brand-new, ultra-lightweight stage in the same Dockerfile (e.g., `FROM nginx:1.27-alpine`), and use `COPY --from=builder /app/dist /usr/share/nginx/html` to copy only the compiled output—leaving all compilers, source files, and build tools behind!
4. Repo [Docker-Multistage-Compose](./Docker-Multistage-Compose/)
   - JavaScript code is usually written in .js files.
   - Create an `index.js` file with a simple HTTP server that will serve the Hello World app
   - `package.json` and `index.js` from your webpage
   - [`npm ci`](https://docs.npmjs.com/cli/v10/commands/npm-ci?v=true) to make sure you're doing a clean install of your dependencies. (`clean-install`)
   - Run `RUN npm install --omit=dev` — Docker automatically downloads `express` into `/app/node_modules` and generates `package-lock.json` inside the container!
   - Copy ONLY What You Need from Stage 1 (`--from=builder`):
     1. How `COPY --from=builder` works: Adding `AS builder` gives Stage 1 an alias/nickname (`builder`). Later in Stage 2, `COPY --from=builder /app/node_modules ./node_modules` tells Docker: "Look inside the temporary container from Stage 1 (`builder`), grab `/app/node_modules`, and copy it into Stage 2's `/app/node_modules`."

5. Test & Verify Your Multi-Stage Build:
   1. Build the image: `docker build -t node-multistage:v1 .`
   2. Run it in the background: `docker run -d -p 8081:8081 --name node-test node-multistage:v1`
   3. Open `http://localhost:8081` in your browser to verify "Hello World!" loads, then clean up (`docker rm -f node-test`).
   4. **Error**: `ERR_CONNECTION_REFUSED` on `localhost:8081` means the `node-test` container exited immediately after starting
      - Check Why the Container Crashed:
        - Confirm the container stopped (check the STATUS column) `docker ps -a`
        - Read the exact Node.js startup error logs `docker logs node-test`
      - `Exited (0)` with blank logs means `index.js` is completely empty (0 bytes) or unsaved locally.
        - When `Node.js` runs an empty file (`node index.js`), it has nothing to execute, finishes cleanly with exit code `0`, and stops the container — because a **Docker container only stays alive while its main foreground process (`node index.js`) is actively running and listening on a port**.

### What Are Node.js, `package.json`, and `.jar`

| App Type | What the Developer Writes | The "Shopping List" of Libraries | The Final Packaged App | What Runs It Inside the Container |
|---|---|---|---|---|
| Node.js (JavaScript) | `index.js` (the actual app code) | `package.json` + `package-lock.json` (lists extra plugins like express that the app needs) | `node_modules`/ folder (downloaded plugins) + `index.js` | `node` `index.js` |
| Java | `.java` source code files | `pom.xml` (Maven) or `build.gradle` (Gradle) | `app.jar` (a single zipped bundle containing the compiled app + all its plugins) | `java -jar` `app.jar` |
| Static Website (HTML) | `index.html`, `style.css` | None needed | The HTML/CSS files themselves | `nginx` web server |

1. Why Multi-Stage Builds Matter for Java (`.jar`) or React/Angular Apps
   - With Java, developers write `.java` files, which cannot run directly—they must first be compiled into an `app.jar` file using a heavy tool called **Maven** (~600 MB).

## Part 2: Docker Compose (Running Multi-Container Apps Locally)

1. Official Doc: [Docker Compose Quickstart](https://docs.docker.com/compose/gettingstarted/)
2. **The Real-World Problem:** How do you run a frontend web app and a backend database (like Redis or PostgreSQL) together locally with one command, and how do the containers find each other without hardcoded IP addresses?
3. [Docker Compose](https://docs.docker.com/compose/intro/features-uses/) Working:
   - Define and manage multi-container apps in one YAML file, streamlining orchestration and replication.
   - Rapid application development: Compose caches the configuration used to create a container. When you restart a service that has not changed, Compose reuses the existing containers. Reusing containers means that you can make changes to your environment quickly.
   - Define all containers in a single `docker-compose.yml` file under a top-level `services:` block (for example, web using your `multistage-app:v1` image and `cache` using `redis:7-alpine`).
   - Docker Compose automatically creates a private bridge network for the project so `web` can talk to `cache` simply by using its service name (`redis://cache:6379`) via Docker's built-in DNS!
4. Create [`docker-compose.yml`](./Docker-Multistage-Compose/docker-compose.yml)
   1. A [service](https://docs.docker.com/reference/compose-file/services/) is an abstract definition of a computing resource within an application which can be scaled or replaced independently from other components. Services are backed by a set of containers, run by the platform according to replication requirements and placement constraints. As services are backed by containers, they are defined by a Docker image and set of runtime arguments. All containers within a service are identically created with these arguments.
   2. In YAML, `environment:` expects either a map (`REDIS_HOST: redis` with a colon and space) or a list (`- REDIS_HOST=redis` with a leading hyphen -).
   3. [Volumes](https://docs.docker.com/reference/compose-file/volumes/) are persistent data stores implemented by the container engine. The top-level `volumes` declaration lets you configure named volumes that can be reused across multiple services.
   4. hyphen (`-`) (which makes it a YAML list instead of a mapping)
5. Commands to Run & Verify
   1. Start both containers in the background: `docker compose up -d --build`
   2. Verify both containers and the auto-created network: `docker compose ps` and `docker network ls`
   3. Test Service Discovery (Internal Container DNS): `docker compose exec web ping -c 2 redis`
      - `docker compose exec` — Runs a command inside an already-running container (similar to `docker exec`)
      - `web` — Tells Docker which container to enter
      - `ping -c 2` — sending 2 packets (`-c 2` = count 2) and stopping automatically (without `-c 2,` Linux ping runs forever)
   4. Verify your web app in browser: Open `http://localhost:8081`.
   5. Tear down cleanly (and test volume persistence): 
      - removes containers & network, keeps redis_data volume: `docker compose down`
      - removes containers, network, and deletes the redis_data volume: `docker compose down -v` 
6. When you ran `docker compose up -d`, Docker Compose automatically created a private **bridge network** for your project and placed both `web` and `redis` onto it, along with an **internal DNS server** (`127.0.0.11`). When `web pings redis`:
   1. Docker's internal DNS automatically translates the service name `redis` into the redis container's private IP address.
   2. In real-world apps, this means your Node.js/Python code never hardcodes database IP addresses (which change every time a container restarts)—it simply connects to `redis:6379`.

## Interview Question

- **Q1:** What happens to data inside a container when `docker compose down` runs, and how do you persist database files? 
  - **Ans:** `docker compose down` deletes containers and the default network, wiping container filesystem changes—persisting data requires attaching a named volume under `volumes:`, which survives docker compose down unless you pass `-v`.
- **Q2:** What is `.dockerignore` and why is it important?"
  - **Ans:** Just like `.gitignore`, it prevents local folders like `.git`, `node_modules`, or `.env` secrets from being sent to the Docker build context, speeding up builds and preventing secret leaks.
