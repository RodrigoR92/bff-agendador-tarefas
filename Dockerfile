# Stage 1: compila a aplicação e gera o arquivo JAR
FROM maven:3-amazoncorretto-21-alpine AS build
WORKDIR /app
COPY . .
RUN mvn clean install -DskipTest

# Stage 2: cria a imagem final somente com o runtime Java
FROM eclipse-temurin:21-jre-alpine

WORKDIR /app

# Copia o JAR gerado no stage de build para a imagem final
COPY --from=build /app/target/*.jar app.jar

# Porta em que a aplicação será disponibilizada
EXPOSE 8083

# Inicia a aplicação ao executar o container
CMD ["java", "-jar", "/app/app.jar"]