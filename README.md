# Spring Boot Jenkins Pipeline Demo (`DEV -> QA -> PROD`)

A minimal Spring Boot 3 + Java 21 project built specifically to learn how Jenkins Declarative Pipelines work end-to-end from GitHub through `DEV -> QA -> PROD`.

## Project Structure

- `pom.xml` — Maven build with Spring Web, Spring Boot Actuator, and JUnit 5 tests
- `mvnw`, `.mvn/` — Maven Wrapper so Jenkins does not require a pre-installed Maven binary
- `src/main/java/com/example/demo/controller/AppController.java` — Exposes `/` and `/api/info`
- `src/main/resources/application-*.yml` — Environment profiles:
  - `dev` (`8081`)
  - `qa` (`8082`)
  - `prod` (`8083`)
- `src/test/java/com/example/demo/AppControllerTest.java` — Integration tests using `MockMvc`
- `scripts/deploy-and-verify.sh` — Starts the packaged JAR with the target profile, checks `/actuator/health` and `/api/info`, and shuts down cleanly
- `Jenkinsfile` — Declarative Jenkins pipeline (`Build -> Test -> Package -> Deploy to DEV -> Deploy to QA -> Approve PROD -> Deploy to PROD`)

## Run Locally

```bash
./mvnw test
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev
```

Then check:
- http://localhost:8081/
- http://localhost:8081/api/info
- http://localhost:8081/actuator/health

## Jenkins Pipeline Stages

1. **Environment Check** — Prints Java version and marks scripts executable.
2. **Build** — Compiles the Spring Boot application (`./mvnw -B clean compile`).
3. **Test** — Runs JUnit tests (`./mvnw -B test`) and publishes JUnit XML results to Jenkins.
4. **Package** — Packages the executable JAR (`./mvnw -B package -DskipTests`) and archives it as a build artifact.
5. **Deploy to DEV** — Boots the JAR with `--spring.profiles.active=dev` on port `8081` and verifies `/actuator/health` and `/api/info`.
6. **Deploy to QA** — Boots the JAR with `--spring.profiles.active=qa` on port `8082` and verifies `/actuator/health` and `/api/info`.
7. **Approve PROD** — Pauses the pipeline for manual approval (`input` step) unless `AUTO_APPROVE_PROD` is enabled.
8. **Deploy to PROD** — Boots the JAR with `--spring.profiles.active=prod` on port `8083` and verifies `/actuator/health` and `/api/info`.
