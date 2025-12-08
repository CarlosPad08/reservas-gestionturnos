# Multi-stage build
FROM eclipse-temurin:17-jdk-alpine AS build
WORKDIR /app
# Copy parent pom.xml
COPY pom.xml ./pom.xml
# Copy all modules (Maven needs them for dependency resolution)
COPY eureka-server/pom.xml ./eureka-server/pom.xml
COPY api-gateway/pom.xml ./api-gateway/pom.xml
COPY api-gateway/src ./api-gateway/src
COPY auth-service/pom.xml ./auth-service/pom.xml
COPY agenda-service/pom.xml ./agenda-service/pom.xml
COPY pagos-service/pom.xml ./pagos-service/pom.xml
COPY notificaciones-service/pom.xml ./notificaciones-service/pom.xml
RUN apk add --no-cache maven && \
    mvn clean package -DskipTests -f /app/pom.xml -pl api-gateway -am && \
    rm -rf /root/.m2

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --from=build /app/api-gateway/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
