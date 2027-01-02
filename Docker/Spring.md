# [Spring]()

### What is Spring (and Spring Boot)?

- **[Spring Framework](https://docs.spring.io/spring-framework/reference/index.html):** The most popular open-source framework for building enterprise applications in **Java**. It handles repetitive backend plumbing like connecting to databases, managing security, and routing web requests.
- **[Spring Boot](https://docs.spring.io/spring-boot/index.html):** An extension of Spring that makes it fast to build standalone, production-ready microservices. It comes with an **embedded web server** (usually Apache Tomcat), meaning you don't have to install a separate server like IIS or Apache—you just package the app into a single `.jar` file and run `java -jar app.jar`.
- [All the dependencies](https://start.spring.io/)

### Who Uses It & Common Use Cases

Large enterprises—especially **banks, fintech, insurance, healthcare, e-commerce, and telecom companies**—heavily rely on Spring Boot. Common use cases include:

- **Microservices:** Breaking a large application into small, independent services (e.g., an Order service, Payment service, User service).
- **REST APIs:** Backends that serve data to mobile apps or frontend websites (React, Angular).
- **Batch Processing:** Running heavy overnight jobs like billing, payroll, or report generation.

### Why You Care as an Azure Cloud Engineer (L2/L3)

- **Containerization (Docker):** Spring Boot apps are packaged into a `.jar` file and wrapped in a Docker container (usually using a lightweight Linux base image with OpenJDK/JRE). You will build and push these images to **Azure Container Registry (ACR)**.
- **Where It Runs on Azure:**
  - **Azure Kubernetes Service (AKS):** The most common enterprise target for Spring Boot microservices.
  - **Azure Container Apps (ACA):** Serverless container hosting for microservices.
  - **Azure Spring Apps** *(Note: Check current migration paths if interviewing—many teams run directly on AKS/ACA now)* or **Azure App Service** (running a Java container or `.jar` directly).
- **Health Checks & Probes:** Spring Boot includes a feature called **Spring Boot Actuator**, which exposes endpoints like `/actuator/health`. As an L2/L3 engineer, you wire these up to your AKS **liveness and readiness probes** or Azure Load Balancer health probes.
- **Configuration & Secrets:** Instead of hardcoding database passwords inside the `.jar` file, Spring Boot reads **Environment Variables**. On Azure, you inject these from **Azure Key Vault** or ConfigMaps/Secrets in Kubernetes.
- **Common L2/L3 Troubleshooting Scenarios:**
  - **OOMKilled (Out of Memory):** Java apps manage memory via the **JVM (Java Virtual Machine)**. If a container's memory limit in AKS is too tight or the JVM heap size (`-Xmx`) isn't tuned to match the container limit, the pod will crash with `OOMKilled`.
  - **Slow Startup Times:** Spring Boot apps can take 10–30+ seconds to start up. If your Kubernetes liveness probe checks too early, it will get stuck in a `CrashLoopBackOff` restart loop. You fix this by tuning `initialDelaySeconds` or using a `startupProbe`.
  - **Observability:** Integrating the **Application Insights Java agent** so developers can see distributed traces, JVM CPU/heap metrics, and exceptions in Azure Monitor.

## [Spring Boot with Docker](https://spring.io/guides/gs/spring-boot-docker)

### Step 1: Regenerate with "Spring Web"

1. Start with to start.spring.io and keep the exact same settings you chose (Gradle - Groovy, Java, 4.2.1, Jar, Java 17),
2. then:Click ADD DEPENDENCIES (top right).
3. Search for Spring Web and select it.
4. Click GENERATE, extract the zip file, and replace your current folder.
5. Install Java on Windows or check the version.
   - `java -version`
   - Install Java 17 on Windows `winget install EclipseAdoptium.Temurin.17.JDK`

### Step 2: Add a Simple Endpoint

- Open `src/main/java/com/example/demo/DemoApplication.java` in VS Code
- Update the code give in tutorial
- Open `build.gradle` in VS Code and update the java veriosn availble in system.

  ```groovy
  java {
      toolchain {
          languageVersion = JavaLanguageVersion.of(21)
      }
  }
  ```

### Step 3: Build the .jar File

- Go the folder path in powershell and then run `.\gradlew.bat build`
- run `java -jar build\libs\demo-0.0.1-SNAPSHOT.jar`
- Run it with Gradle `.\gradlew.bat bootRun`
- Check `http://localhost:8080`

### Step 4: Create the Dockerfile

- In the root of your current folder (same level as build.gradle and gradlew), create a file named Dockerfile.

  ```dockerfile
  FROM eclipse-temurin:17-jdk-alpine
  VOLUME /tmp
  ARG JAR_FILE=build/libs/*.jar
  COPY ${JAR_FILE} app.jar
  ENTRYPOINT ["java","-jar","/app.jar"]
  ```

  ```dockerfile
  FROM eclipse-temurin:21-jdk-alpine
  VOLUME /tmp
  ARG JAR_FILE=build/libs/*.jar
  COPY ${JAR_FILE} app.jar
  ENTRYPOINT ["java","-jar","/app.jar"]
  ```

### Step 5: Build and Run the Docker Container

- `docker build -t springio/gs-spring-boot-docker .`
- `docker run -p 8080:8080 springio/gs-spring-boot-docker`
- Open your browser and go to `http://localhost:8080`

### Option 2: Skip Installing Java — Build Inside Docker (Multi-Stage Dockerfile)

- Replace your `Dockerfile` with this multi-stage version:

  ```dockerfile
  # Stage 1: Build the JAR inside a container that already has Java 17
  FROM eclipse-temurin:17-jdk-alpine AS build
  WORKDIR /app
  COPY . .
  RUN chmod +x gradlew && ./gradlew build -x test

  # Stage 2: Run the JAR in a smaller final image
  FROM eclipse-temurin:17-jre-alpine
  WORKDIR /app
  COPY --from=build /app/build/libs/*.jar app.jar
  ENTRYPOINT ["java", "-jar", "/app/app.jar"]
  ```

- `docker build -t springio/gs-spring-boot-docker .`
- `docker run -p 8080:8080 springio/gs-spring-boot-docker`


### How to Answer in an Interview

- **Q1:***"Have you worked with Spring Boot?"*, a strong L2/L3 answer sounds like:
  - **Ans:** "I don't develop in Java, but from a cloud engineering perspective, I know Spring Boot is a Java framework used to build microservices packaged as self-contained JAR files with an embedded Tomcat server. On Azure, my role is containerizing those apps with Docker, pushing them to ACR, deploying them to AKS or App Service, configuring health probes via Actuator endpoints, externalizing secrets with Key Vault, and troubleshooting JVM-specific issues like memory limits (`OOMKilled`) or slow startup probes."
