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
