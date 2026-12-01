FROM maven:3-amazoncorretto-21-alpine AS build
WORKDIR /app
COPY . .
RUN mvn clean install -DskipTest

FROM eclipse-temurin:21-jre-alpine

WORKDIR /app

COPY --from=build /app/target/*.jar app.jar

EXPOSE 8083

CMD ["java", "-jar", "/app/bff-agendador.jar"]