# API (já compilada) + sistema web. Só precisa do Java para rodar.
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
# As bibliotecas mudam pouco: ficam numa camada separada do código da API.
COPY app/lib lib
COPY app/app.jar app.jar
COPY web web
ENV WEB_PASTA=/app/web
EXPOSE 8080
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=60", "-jar", "app.jar"]
