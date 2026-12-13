FROM maven:3.9-eclipse-temurin-17 AS runner-build

WORKDIR /build
COPY pom.xml ./
COPY src/ ./src/
RUN mvn -B -ntp package

FROM maven:3.9-eclipse-temurin-17 AS redis-build

WORKDIR /redis

ADD https://codeload.github.com/potoo0/flink-connector-redis/tar.gz/53c40fd52978ed959e1980e5ab15d05945de31f4 /tmp/redis-connector.tar.gz
RUN tar -xzf /tmp/redis-connector.tar.gz --strip-components=1 \
    && mvn -B -ntp -Dmaven.test.skip=true -Dspotless.check.skip=true package

FROM flink:1.20-java17

COPY --from=runner-build /build/target/connectors/flink-sql-connector-kafka-*.jar /opt/flink/lib/
COPY --from=runner-build /build/target/flink-sql-runner.jar /opt/flink/usrlib/flink-sql-runner.jar
ADD --chmod=0644 https://repo.maven.apache.org/maven2/org/apache/flink/flink-connector-jdbc/3.4.0-1.20/flink-connector-jdbc-3.4.0-1.20.jar /opt/flink/lib/
ADD --chmod=0644 https://repo.maven.apache.org/maven2/org/postgresql/postgresql/42.7.7/postgresql-42.7.7.jar /opt/flink/lib/
ADD --chmod=0644 https://repo.maven.apache.org/maven2/org/apache/flink/flink-sql-connector-postgres-cdc/3.4.0/flink-sql-connector-postgres-cdc-3.4.0.jar /opt/flink/lib/
COPY --from=redis-build /redis/target/flink-sql-connector-redis-1.4.5.jar /opt/flink/lib/


USER flink