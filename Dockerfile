# Build WAR bang Maven, chay bang Tomcat 10.1 (dung cho Render)
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn -q clean package -DskipTests

FROM tomcat:10.1-jdk17-temurin
# Xoa webapp mac dinh, dat WAR thanh ROOT de URL khong co ten project
RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=build /app/target/football-field-booking.war /usr/local/tomcat/webapps/ROOT.war
# Render cap cong qua bien PORT; Tomcat mac dinh 8080
EXPOSE 8080
CMD ["sh", "-c", "sed -i \"s/port=\\\"8080\\\"/port=\\\"${PORT:-8080}\\\"/\" /usr/local/tomcat/conf/server.xml && catalina.sh run"]
