FROM docker.tools.irn.internal/base/java-sdk:1.0.0 AS build
WORKDIR /app

COPY pom.xml ./
RUN mvn -B -q dependency:go-offline

COPY src ./src
RUN mvn -B -DskipTests clean package && ls -lh target

FROM docker.tools.irn.internal/base/java-jre:1.0.0
WORKDIR /app

COPY --from=build --chown=javauser:javauser /app/target/*.jar /app/app.jar

EXPOSE 8080

USER javauser:javauser

ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar /app/app.jar"]
