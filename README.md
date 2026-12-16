## Real-Time Lookup Joins with Flink, Kafka, PostgreSQL and Redis

![Java](https://img.shields.io/badge/Java-17+-orange?logo=openjdk&logoColor=white)
![Maven](https://img.shields.io/badge/Maven-3.9+-C71A36?logo=apachemaven&logoColor=white)
![Apache Flink](https://img.shields.io/badge/Apache%20Flink-1.20-E6526F?logo=apacheflink&logoColor=white)
![Apache Kafka](https://img.shields.io/badge/Apache%20Kafka-4.0-black?logo=apachekafka&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15+-336791?logo=postgresql&logoColor=white)
![Redis](https://img.shields.io/badge/Redis-8+-DC382D?logo=redis&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![Kubernetes](https://img.shields.io/badge/Kubernetes-Kind-326CE5?logo=kubernetes&logoColor=white)

This project demonstrates how to improve lookup performance in a streaming data pipeline while keeping reference data synchronized with its source.

Instead of querying PostgreSQL directly for every incoming order, Redis acts as a fast lookup store. Apache Flink continuously captures changes from PostgreSQL and updates Redis, allowing incoming orders to retrieve the latest available customer discount during stream processing.

Apache Kafka handles the incoming order stream and the resulting discounted orders, while Flink performs the CDC synchronization and temporal lookup join.

### Architecture Diagram
<img width="804" height="437" alt="flink-cdc excalidraw" src="https://github.com/user-attachments/assets/963ede83-fa7c-43a8-ab2a-a70bac806162" />


#### Flink Job
<img width="1351" height="623" alt="image" src="https://github.com/user-attachments/assets/9844c618-2aa2-4671-a49b-712a95c856b2" />
