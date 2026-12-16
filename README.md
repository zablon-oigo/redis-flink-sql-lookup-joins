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

### Project Setup

#### 1. Clone the Repository

```bash
git clone https://github.com/zablon-oigo/redis-flink-sql-lookup-joins.git
cd redis-flink-sql-lookup-joins
```

#### 2. Start the Infrastructure

Start the Docker Compose services:

```bash
docker compose up -d
```

Verify that the containers are running:

```bash
docker compose ps
```

#### 3. Configure the Docker Gateway IP

The Flink pods need to access services running on the Docker host, including PostgreSQL, Redis, and Kafka.

Retrieve the Docker gateway IP:

```bash
docker network inspect bridge \
  --format='{{(index .IPAM.Config 0).Gateway}}'
```

The Kubernetes deployment template uses this variable:

```yaml
hostAliases:
  - ip: "${DOCKER_GATEWAY_IP}"
    hostnames:
      - host.docker.internal
```

#### 4. Create the Kubernetes Cluster

Create a multi-node Kind cluster:

```bash
kind create cluster --name demo --config kind-multi-node.yaml
```

#### 5. Deploy Flink Resources

Create the Flink namespace if it does not already exist:

```bash
kubectl create namespace flink --dry-run=client -o yaml | kubectl apply -f -
```

Install cert-manager

```sh
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.18.2/cert-manager.yaml
```

Wait until all pods are running:
```sh
kubectl get pods -n cert-manager
```

Install the Flink Kubernetes Operator
```sh
helm upgrade --install flink-kubernetes-operator \
  flink-operator-repo/flink-kubernetes-operator \
  --namespace flink \
  --create-namespace
```


Apply the Kubernetes manifests:

```bash
kubectl apply -f flink/
```

Check the deployed resources:

```bash
kubectl get pods -n flink
kubectl get flinkdeployments -n flink
```

#### 6. Access the Web Interfaces

Once the services are running, access the following interfaces:

| Service | URL | Purpose |
|---|---|---|
| Flink Dashboard | http://localhost:30082 | Monitor Flink jobs and execution |
| Redis Insight | http://localhost:8001 | Inspect Redis keys and values |
| AKHQ | http://localhost:8087 | Explore Kafka topics and messages |


#### Flink Job
<img width="1351" height="623" alt="image" src="https://github.com/user-attachments/assets/9844c618-2aa2-4671-a49b-712a95c856b2" />
