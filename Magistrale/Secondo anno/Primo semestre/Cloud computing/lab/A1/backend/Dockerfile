FROM maven:3.9-eclipse-temurin-21
WORKDIR /app

COPY . .
RUN mvn clean package -DskipTests -B

ENV SPRING_PROFILES_ACTIVE=prod
EXPOSE 8081

ENTRYPOINT ["java", "-jar", "target/app-0.0.1-SNAPSHOT.jar"]