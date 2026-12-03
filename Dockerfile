# Multi-stage Dockerfile for OMRS (Java JSP/Servlet + Apache Tomcat 9)
# Compatible with Railway, Render, Fly.io, and Docker Compose.

FROM tomcat:9.0-jdk17-temurin AS builder

WORKDIR /build

COPY web ./web
COPY src/java ./src/java

RUN mkdir -p /app/ROOT/WEB-INF/classes \
    && cp -r web/. /app/ROOT/ \
    && rm -f /app/ROOT/WEB-INF/lib/javaee-web-api-8.0.jar \
    && find src/java -name "*.java" > /tmp/sources.txt \
    && javac -encoding UTF-8 \
        -cp "/usr/local/tomcat/lib/*:web/WEB-INF/lib/*" \
        -d /app/ROOT/WEB-INF/classes \
        @/tmp/sources.txt

FROM tomcat:9.0-jdk17-temurin

ENV OMRS_UPLOAD_DIR=/data/uploads \
    PORT=8080 \
    JAVA_OPTS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0 -Djava.security.egd=file:/dev/./urandom"

RUN rm -rf /usr/local/tomcat/webapps/* \
    && mkdir -p /data/uploads

COPY --from=builder /app/ROOT /usr/local/tomcat/webapps/ROOT
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN sed -i 's/\r$//' /usr/local/bin/docker-entrypoint.sh \
    && chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
