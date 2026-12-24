## Preparation
```bash
mkdir ~/sa.it-academy.by/Anatoliy_Radevich/09.Docker.Basic.concept
cd ~/sa.it-academy.by/Anatoliy_Radevich/09.Docker.Basic.concept
```
## Task1

> Install dependencies, add GPG-key of Docker
```bash
sudo apt update
sudo apt install -y ca-certificates curl gnupg lsb-release
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
```

> Connect to official Docker-repositoty
```bash
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
```

> Install Docker Engine
```bash
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
```

> Add current user to docker-group. It allows to run command without *sudo*
```bash
sudo usermod -aG docker $USER
newgrp docker
```

> Check versions 
```bash
docker --version
#Docker version 29.10.2, build 57d3ebd
```
> Run container *hello-world*
```bash
docker run hello-world
# Status: Downloaded newer image for hello-world:latest
# Hello from Docker!
# This message shows that your installation appears to be working correctly.
```
> Check list (table) of containers
```bash
docker ps
# Useless info 
# CONTAINER ID    IMAGE    COMMAND    CREATED    STATUS    PORTS    NAMES

docker ps -a
# CONTAINER ID    IMAGE         COMMAND    CREATED          STATUS                     PORTS    NAMES
# 7c640ffb0137    hello-world   "/hello"   31 seconds ago   Exited (0) 30 seconds ago           objective_ganguly
```

## Task2

> Create folder for task2
```bash
cd ~/sa.it-academy.by/Anatoliy_Radevich/09.Docker.Basic.concept
mkdir task2
cd task2
```
> Create file *package.json*
```bash
cat << 'EOF' > package.json
{
  "name": "docker-node-web",
  "version": "1.0.0",
  "description": "Simple Node.js web app in Docker",
  "main": "app.js",
  "scripts": {
    "start": "node app.js"
  },
  "dependencies": {
    "express": "^4.21.0"
  }
}
EOF
```

> Create file *app.js*
```bash
cat << 'EOF' > app.js
const express = require('express');
const os = require('os');

const app = express();
const PORT = process.env.PORT || 3000;

app.get('/', (req, res) => {
  res.send(`
    <h1>Hello from Node.js in Docker!</h1>
    <p><strong>Container ID (Hostname):</strong> ${os.hostname()}</p>
    <p><strong>Architecture:</strong> ${os.arch()}</p>
  `);
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server is running on http://0.0.0:${PORT}`);
});
EOF
```
> Create file *.dockerignore*. Local garbage-files will not appear within *image*
```bash
cat << 'EOF' > .dockerignore
node_modules
npm-debug.log
EOF
```

> Create *Dockerfile*
```bash
cat << 'EOF' > Dockerfile
FROM node:22-alpine

WORKDIR /app

ENV NODE_ENV=production \
    PORT=3000

COPY package.json ./
RUN npm install --omit=dev

COPY app.js ./

EXPOSE 3000

CMD ["npm", "start"]
EOF
```

> Gather *Docker-image*
```bash
docker build -t my-node-app:1.0 .
# [+] Building 10.9s (10/10) FINISHED 
```

> Run container in background mode (used flag *-d*)
```bash
docker run -d -p 3000:3000 --name node-container my-node-app:1.0
```

> Check created und run container
```bash
docker ps -a
```
> Check application (1 way)
```bash
curl http://localhost:3000
```

> Check application (2 way)
```bash
hostname -I
# 192.168.64.62 ....
curl http://192.168.64.62:3000
```

> Check result
> <h1>Hello from Node.js in Docker!</h1>
> <p><strong>Container ID (Hostname):</strong> b20086c86f37</p>
> <p><strong>Architecture:</strong> arm64</p>

> Stop and remove created container
```bash
docker stop node-container
docker rm node-container
```

## Task3
> I chose Java
> I need directory for Maven
```bash
cd ~/sa.it-academy.by/Anatoliy_Radevich/09.Docker.Basic.concept
mkdir -p task3/src/main/java/com/example
cd task3
```

> Create config-file *pom.xml*
```bash
cat << 'EOF' > pom.xml
<project xmlns="http://apache.org"
         xmlns:xsi="http://w3.org"
         xsi:schemaLocation="http://apache.org http://apache.org">
    <modelVersion>4.0.0</modelVersion>

    <groupId>com.example</groupId>
    <artifactId>java-docker-demo</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.source>21</maven.compiler.source>
        <maven.compiler.target>21</maven.compiler.target>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    </properties>

    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-jar-plugin</artifactId>
                <version>3.4.2</version>
                <configuration>
                    <archive>
                        <manifest>
                            <mainClass>com.example.App</mainClass>
                        </manifest>
                    </archive>
                </configuration>
            </plugin>
        </plugins>
    </build>
</project>
EOF
```
> Create code of application
```bash
cat << 'EOF' > src/main/java/com/example/App.java
package com.example;

import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.io.OutputStream;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;

public class App {
    public static void main(String[] args) throws IOException {
        int port = 8080;
        HttpServer server = HttpServer.create(new InetSocketAddress(port), 0);

        server.createContext("/", exchange -> {
            String hostname = InetAddress.getLocalHost().getHostName();
            String arch = System.getProperty("os.arch");
            String response = String.format(
                "Hello from Multi-stage Java App!\nContainer Hostname: %s\nArchitecture: %s\n",
                hostname, arch
            );
            byte[] bytes = response.getBytes(StandardCharsets.UTF_8);
            exchange.getResponseHeaders().set("Content-Type", "text/plain; charset=UTF-8");
            exchange.sendResponseHeaders(200, bytes.length);
            try (OutputStream os = exchange.getResponseBody()) {
                os.write(bytes);
            }
        });

        server.start();
        System.out.println("Java HTTP Server started on port " + port);
    }
}
EOF
```

> Create **Multi-stage Dockerfile**
```bash
cat << 'EOF' > Dockerfile
# Stage 1: Build stage (JDK + Maven)
FROM maven:3.9-eclipse-temurin-21-alpine AS builder

WORKDIR /build

# Copy pom.xml and sources
COPY pom.xml .
COPY src ./src

# Compile and pack application in JAR
RUN mvn clean package -DskipTests

# Stage 2: Runtime stage (only JRE without Maven and JDK)
FROM eclipse-temurin:21-jre-alpine

WORKDIR /app

# Copy only compiled JAR from Stage 1
COPY --from=builder /build/target/java-docker-demo-1.0.0.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
EOF
``` 

> Build **multi-stage image**
```bash
docker build -t java-multistage:1.0 .
# [+] Building 25.7s (14/14) FINISHED 
```

> Compare sizes of builded image and final image
```bash
docker images | grep -E "maven|java-multistage"
# java-multistage:1.0   0b6b28b6dc05        295MB         76.3MB 
```

> Run container
```bash
docker run -d -p 8080:8080 --name java-app java-multistage:1.0
```

> Check response and check container
```bash
curl http://localhost:8080
# Hello from Multi-stage Java App!
# Container Hostname: cd9b9ab4e5ca
# Architecture: aarch64

docker ps -a
#CONTAINER ID   IMAGE                 COMMAND               CREATED          STATUS         PORTS  					  NAMES
cd9b9ab4e5ca	java-multistage:1.0   "java -jar app.jar"   43 seconds ago   Up 42 seconds  0.0.0.0:8080->8080/tcp, [::]:8080->8080/tcp   java-app
7c640ffb0137    hello-world           "/hello"              2 hours ago      Exited (0) 2 hours ago                                       objective_ganguly
```

> Stop and remove docker container
```bash
docker stop java-app
docker rm java-app
```

> Create GitHub-workflow
```bash
mkdir -p ~/sa.it-academy.by/.github/workflows

cat << 'EOF' > ~/sa.it-academy.by/.github/workflows/docker_build.yml
name: Build and Push Java Multi-stage Image

on:
  push:
    branches: [ "md-sa2-37-26" ]
    paths:
      - 'Anatoliy_Radevich/09.Docker.Basic.concept/task3/**'
  workflow_dispatch:

env:
  IMAGE_NAME: ${{ secrets.DOCKERHUB_USERNAME }}/java-multistage-demo
  IMAGE_TAG: ${{ github.run_number }}

jobs:
  build-and-push:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Log in to Docker Hub
        uses: docker/login-action@v3
        with:
          username: ${{ secrets.DOCKERHUB_USERNAME }}
          password: ${{ secrets.DOCKERHUB_TOKEN }}

      - name: Build and push Docker image
        uses: docker/build-push-action@v6
        with:
          context: ./Anatoliy_Radevich/09.Docker.Basic.concept/task3
          push: true
          tags: |
            ${{ env.IMAGE_NAME }}:${{ env.IMAGE_TAG }}
            ${{ env.IMAGE_NAME }}:latest

      - name: Notify Slack on Success
        if: success()
        uses: slackapi/slack-github-action@v2.0.0
        with:
          webhook: ${{ secrets.SLACK_WEBHOOK_URL }}
          webhook-type: incoming-webhook
          payload: |
            {
              "text": "✅ *Java Docker Build & Push Succeeded!*\n*Image:* `${{ env.IMAGE_NAME }}:${{ env.IMAGE_TAG }}`\n*Commit:* ${{ github.sha }}"
            }

      - name: Notify Slack on Failure
        if: failure()
        uses: slackapi/slack-github-action@v2.0.0
        with:
          webhook: ${{ secrets.SLACK_WEBHOOK_URL }}
          webhook-type: incoming-webhook
          payload: |
            {
              "text": "❌ *Java Docker Build & Push Failed!*\n*Image:* `${{ env.IMAGE_NAME }}:${{ env.IMAGE_TAG }}`\n*Run URL:* ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}"
            }
EOF
```

> I solved to create secrets in https://github.com/AnatoliyRadevich1/sa.it-academy.by/settings/secrets/actions
> DOCKERHUB_USERNAME - anatoliyradevich
> docker.com - Account settings - Personal access tokens - press button "Generate new token" 
> Page of generating token - Access token description is *github-actions* - Repository permissions is *Repo Read & Write* - press button "Generate"
---
> Run - docker login -u anatoliyradevich
> DOCKERHUB_TOKEN - <MY-HIDDEN-DOCKERHUB-TOKEN>


> https://api.slack.com/apps - press button "Generate token" - Select workspace *sa.it-academy.by*
> Access token (expires in 12 hours)
> <MY-HIDDEN-ACCESS-TOKEN>
> Refresh token
> <MY-HIDDEN-REFRESH-TOKEN>
> https://api.slack.com/apps - button "Create new app" - Pick features - App name "Docker notifier", Workspace **Anatoliy** (Using workspace **sa.it-academy.by** is prohibited)
> Press button *Next* 3 times, than *Create anyway*
> New page - left menu - Features - Incomming webhooks - Activate Incoming Webhooks (turn **On**)
> Copy link 
> curl -X POST -H 'Content-type: application/json' --data '{"text":"Hello, World!"}' YOUR_WEBHOOK_URL_HERE
> Button "Add new webhook"
> Where do you want to use Docker notifier (Slack)? - Anatoliy
> Channel for webhook - Anatoly Radevich (in cyrrilic) (you) - Press Button *Allow*
> curl -X POST -H 'Content-type: application/json' --data '{"text":"Hello, World!"}' https://hooks.slack.com/services/<MY-HIDDEN-PART-OF-LINK>
> SLACK_WEBHOOK_URL - <MY-HIDDEN-SLACK-WEBHOOK>
---
> https://github.com/AnatoliyRadevich1/sa.it-academy.by/settings/secrets/actions
> Add secrets DOCKERHUB_TOKEN, DOCKERHUB_USERNAME, SLACK_WEBHOOK_URL
