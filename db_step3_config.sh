#!/usr/bin/env bash
set -euo pipefail

echo "==> Étape 3 : Initialisation du socle backend Spring Boot"

if ! command -v java >/dev/null 2>&1; then
  echo "ERREUR : java n'est pas installé ou pas dans le PATH."
  exit 1
fi
if ! command -v mvn >/dev/null 2>&1; then
  echo "ERREUR : mvn n'est pas installé ou pas dans le PATH."
  exit 1
fi

echo "Java :"
java -version
echo "Maven :"
mvn -version
echo ""

BASE="backend/src/main/java/com/fasorelais/api"
RES="backend/src/main/resources"
mkdir -p "$BASE" "$RES/db/migration" "backend/src/test/java/com/fasorelais/api"

cat << 'POM' > backend/pom.xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.4.2</version>
        <relativePath/>
    </parent>

    <groupId>com.fasorelais</groupId>
    <artifactId>api</artifactId>
    <version>0.0.1-SNAPSHOT</version>
    <name>fasorelais-api</name>
    <description>API REST FasoRelais (MVP V1)</description>

    <properties>
        <java.version>17</java.version>
        <flyway.version>11.1.0</flyway.version>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-jpa</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-validation</artifactId>
        </dependency>
        <dependency>
            <groupId>org.postgresql</groupId>
            <artifactId>postgresql</artifactId>
            <scope>runtime</scope>
        </dependency>
        <dependency>
            <groupId>org.flywaydb</groupId>
            <artifactId>flyway-core</artifactId>
        </dependency>
        <dependency>
            <groupId>org.flywaydb</groupId>
            <artifactId>flyway-database-postgresql</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
POM

cat << 'JAVA' > "$BASE/FasoRelaisApiApplication.java"
package com.fasorelais.api;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class FasoRelaisApiApplication {
    public static void main(String[] args) {
        SpringApplication.run(FasoRelaisApiApplication.class, args);
    }
}
JAVA

cat << 'YML' > "$RES/application.yml"
spring:
  application:
    name: fasorelais-api

  datasource:
    url: ${DB_URL:jdbc:postgresql://localhost:5432/fasorelais_db}
    username: ${DB_USER:fasorelais_user}
    password: ${DB_PASSWORD:change_me_local}
    driver-class-name: org.postgresql.Driver

  jpa:
    hibernate:
      ddl-auto: validate
    open-in-view: false
    properties:
      hibernate:
        format_sql: true

  flyway:
    enabled: true
    locations: classpath:db/migration
    baseline-on-migrate: true

  servlet:
    multipart:
      max-file-size: 10MB
      max-request-size: 10MB

server:
  port: 8080

app:
  storage:
    pdf-dir: ${PDF_DIR:./uploads/pdf}
  security:
    jwt:
      secret: ${JWT_SECRET:change_me_local_secret_at_least_32_chars_long}
      expiration-ms: 86400000
  admin:
    email: ${ADMIN_EMAIL:admin@fasorelais.bf}
    password: ${ADMIN_PASSWORD:Admin123!}
YML

echo "==> Compilation Maven de vérification..."
(cd backend && mvn -q -DskipTests compile)

echo "==> Étape 3 terminée : backend prêt à lancer Flyway."
