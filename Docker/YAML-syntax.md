# [YAML](https://yaml.org/)

- [1. YAML Syntax Rules](#1-yaml-syntax-rules)
- [2. `Dockerfile` vs. `docker-compose.yml`](#2-dockerfile-vs-docker-composeyml)
- [3. Essential Deployment Settings in `Dockerfile` & `docker-compose.yml`](#3-essential-deployment-settings-in-dockerfile--docker-composeyml)
- [4. Production project](#4-production-project)
- [5. Testing ENTRYPOINT vs. CMD hands-on](#5-testing-entrypoint-vs-cmd-hands-on)
- Docker Deployment Best Practices: [Dockerfile Best Practices](https://docs.docker.com/build/building/best-practices/) | [Docker Compose Production Guide](https://docs.docker.com/compose/how-tos/production/)

## 1. YAML Syntax Rules

1. YAML is simply a structured way to write settings using indentation instead of curly braces { }.
2. YAML Practice : [Learn YAML in Y Minutes](https://learnxinyminutes.com/yaml/)

### The 4 Golden Rules of YAML:

1. **Spaces Only (Never Tabs)**: Always indent with **2 spaces** per level. Pressing the Tab key in an editor without space-conversion breaks YAML parsers immediately.
2. **Mappings (Key-Value Pairs)**: Always put **one space after the colon**:
   - Valid: `image: redis:7-alpine`
   - Invalid: `image:redis:7-alpine` (missing space) or `image : redis:7-alpine` (space before colon)
3. **Lists / Arrays** (`-` Hyphen): Use a leading hyphen + space (`-` ) when providing multiple items under one key:

    ```yaml
    ports:
      - "8081:8081"
      - "8082:8082"
    ```

4. **Booleans & Strings**: Wrap port mappings (`"8080:80"`) and versions (`"3.8"`) in quotes so YAML doesn't misread 80:80 as a base-60 time number!

### The Dockerfile consists of the following commands:

- FROM: tells Docker what base image to use as a starting point.
- RUN: executes commands inside the container.
- WORKDIR: changes the active directory.
- USER: changes the active user for the rest of the commands.
- EXPOSE: tells Docker which ports should be mapped outside the container.
- CMD: defines the command to run when the container starts.

## 2. `Dockerfile` vs. `docker-compose.yml`

| File | Phase | What It Does | Real-World Analogy |
|---|---|---|---|
| `Dockerfile` | Build Phase (CI) | Packages your app code + runtime + dependencies into an immutable Image. | Baking a frozen pizza and sealing it in a box. |
| `docker-compose.yml` | Run / Deploy Phase (CD) | Defines how one or more images run together (ports, networks, environment variables, restart policies, storage volumes). | Heating the pizza alongside garlic bread and drinks at dinner time. |

## 3. Essential Deployment Settings in `Dockerfile` & `docker-compose.yml`

- [Dockerfile reference](https://docs.docker.com/reference/dockerfile/#overview) | [CMD](https://docs.docker.com/reference/dockerfile/#cmd) | [ENTRYPOINT](https://docs.docker.com/reference/dockerfile/#entrypoint)
  1. `CMD` - Specify default commands. The `CMD` instruction sets the command to be executed when running a container from an image.
  2. `ENTRYPOINT` - Specify default executable. `ENTRYPOINT` sets the executable that runs when a container starts. If you would like your container to run the same executable every time, then you should consider using `ENTRYPOINT` in combination with `CMD`.
  3. [Understand how CMD and ENTRYPOINT interact](https://docs.docker.com/reference/dockerfile/#understand-how-cmd-and-entrypoint-interact): Both CMD and ENTRYPOINT instructions define what command gets executed when running a container.
- **Production Dockerfile Deployment Concepts**:
  1. **`CMD` vs. `ENTRYPOINT`**
     - `CMD ["node", "index.js"]`: Default startup command—can be easily overridden when running docker run myapp sh.
     - `ENTRYPOINT ["node"]`: Locks the main executable so arguments passed to `docker run` get appended to it (often paired with `CMD ["index.js"]`).
  2. `USER` (**Security Hardening**): By default, containers run as `root`. Adding `USER node` before `CMD` ensures your app runs as a **non-root user** so an attacker cannot gain root access if the app is compromised.
  3. **`HEALTHCHECK`**: Tells Docker how to test if your app is actually responding (e.g., `curl -f http://localhost:8081/ || exit 1`), not just whether the process is alive.
- **Production docker-compose.yml Deployment Concepts**:
  1. **`restart: unless-stopped`**: Ensures your containers automatically restart if the server reboots or the app crashes.
  2. **`env_file: .env`**: Keeps sensitive database passwords and API keys out of `docker-compose.yml` (so you never commit secrets to Git).
  3. **`networks`**: (Network Isolation): Putting `frontend` (web) and `backend` (database) on separate custom networks so public traffic cannot reach the database directly.

## 4. Production project

1. Repo: [Docker-Prod-Deploy](./Docker-Prod-Deploy/)
2. Create a new folder with useful name and copy 5 files from the above repo.
   - `package.json` — Standard Express app dependency file
   - `index.js` — Update your Express route so it reads the environment variables passed from your `.env` file (`process.env.APP_MESSAGE` and `process.env.DB_HOST`) and prints them on the webpage (`http://localhost:8082`), proving your `.env` config injected cleanly into the running container!
   - `.env` — Plain text `KEY=VALUE` file (no spaces around `=`, no quotes needed)
   - `Dockerfile` (Multi-Stage + Non-Root USER Security): 
      - Add **Security Hardening**: Right before `EXPOSE` and `CMD`, add `USER node` (the official node:22-alpine image already includes a built-in non-root user named `node`!).
      - If your app ever needs to write files to `/app`, you would use `COPY --from=builder --chown=node:node ...` so the `node` user owns the files instead of `root`!.
      - Both `ports:` and service-level `volumes:` expect a YAML list with a leading hyphen (`-` ).
   - `docker-compose.yml` (Restart Policy + .env File + Database Service):
     - `restart: unless-stopped` — 
3. Verification Commands:
   1. Run `docker compose up -d --build`
   2. Verify Non-Root User (`USER node`): `docker compose exec web whoami`
   3. Verify `.env` Injection in Browser: Open `http://localhost:8082` — see your custom `.env` message and `postgres-db` hostname rendered live.
   4. Verify restart: unless-stopped Self-Healing:
      - Simulate an app crash by killing the main Node process inside the container (`docker compose exec web kill 1`), wait 3 seconds.
      - Run `docker compose ps` — watch Docker automatically restart `web` (`Up X seconds`, `Restarts: 1`)!
   5. Clean Up When Done: `Run docker compose down -v` to remove the containers, network, and pg_data volume cleanly.
4. To test a Dockerfile standalone (without `docker-compose.yml`)
   - Build the image from the Dockerfile: `docker build -t my-test-app:v1 .`
   - Run a container from that built image (passing your .env file directly with --env-file):

      ```powershell
      docker run -d -p 8082:8082 --env-file .env --name test-container my-test-app:v1
      ```

   - Verified at `http://localhost:8082`
   - Clean up with `docker rm -f test-container`.

## 5. Testing ENTRYPOINT vs. CMD hands-on

1. Repo: [Entrypoint-Cmd-Test](./Entrypoint-Cmd-Test/)
2. Hands-On Experiment (ENTRYPOINT + CMD)
   - Dockerfile:
     1. `ENTRYPOINT ["echo", "Hello"]` (locks the main executable so echo Hello always runs)
     2. `CMD ["World"]` (sets the default argument that gets passed to ENTRYPOINT unless overridden)
3. Build the image: `docker build -t greet-test .`
4. Run Experiment A — Default Behavior (No Extra Arguments): `docker run --rm greet-test`
   - Docker combines `ENTRYPOINT + CMD` -> executes `echo Hello World` -> prints `Hello World` (and --rm automatically deletes the stopped container!).
5. Run Experiment B — Overriding CMD at Runtime: `docker run --rm greet-test Docker`
   - Passing `Docker` at the end of `docker run` replaces CMD ["World"], while keeping ENTRYPOINT ["echo", "Hello"] locked -> executes `echo Hello Docker` -> prints `Hello Docker`!.
6. Run Experiment C — Overriding ENTRYPOINT Explicitly: `docker run --rm --entrypoint hostname greet-test`
   - Only the explicit `--entrypoint` flag can override `ENTRYPOINT`, running hostname instead of `echo`.
7. Use Case:
   - Use `ENTRYPOINT` (in JSON exec form `["..."]`) for the **fixed command/program** you always want the container to run (e.g., `ENTRYPOINT ["node"]` or `ENTRYPOINT ["nginx", "-g", "daemon off;"]`).
   - Use `CMD` (in JSON exec form `["..."]`) for the **default arguments** that users or `docker-compose.yml` (`command:`) can easily swap out at runtime (e.g., `CMD ["index.js"]`).
8. Quick Real-World Example:— 
   - Imagine a container built with
     - `ENTRYPOINT ["ping"]` (fixed tool)
     - `CMD ["google.com"]` (default target)
   - If you run `docker run --rm my-ping` -> it pings `google.com` (uses CMD).
   - If you run `docker run --rm my-ping 8.8.8.8` -> `8.8.8.8` overrides `CMD`, so it runs `ping 8.8.8.8`!
9. **ENTRYPOINT is the fixed program** that always runs when the container starts (for example, `ENTRYPOINT ["node"]` or `ENTRYPOINT ["nginx"]`). It is meant to stay locked unless someone explicitly uses `docker run --entrypoint`.
10. **`CMD` provides the default arguments** (or default command if no `ENTRYPOINT` is set) that you can **easily replace at runtime** simply by typing new arguments at the end of `docker run <image> <new-arguments>` (or via `command:` in `docker-compose.yml`).
