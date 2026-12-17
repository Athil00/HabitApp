# Stage 1: Build the application
FROM maven:3.9.12-eclipse-temurin-21 AS build

WORKDIR /app

COPY pom.xml .
COPY src ./src

RUN mvn clean package -DskipTests

# Stage 2: Run the application
FROM eclipse-temurin:21-jre

WORKDIR /app

COPY --from=build /app/target/habit-tracker.jar app.jar

# Create and use a non-root user
RUN useradd --system --uid 1001 appuser
USER 1001

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
