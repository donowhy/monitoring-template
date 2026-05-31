# Grafana, Alloy, Prometheus, Loki monitoring demo

This repository is a local monitoring playground. It runs a Spring Boot test
service and provisions a Grafana dashboard automatically.

## Data flow

```text
Spring Boot /actuator/prometheus --> Prometheus --> Grafana
Spring Boot Docker logs --> Alloy --> Loki --> Grafana
```

## Start the stack

Prerequisites: Docker with the Compose plugin and `curl`.

```bash
docker compose up --build -d
docker compose ps
```

The first build downloads the Gradle builder image and Java dependencies, so it
can take a few minutes.

## Open the UIs

| Service | URL | Notes |
| --- | --- | --- |
| Grafana | http://localhost:3000 | Login with `admin` / `admin` |
| Prometheus | http://localhost:9090 | Query metrics and inspect targets |
| Loki | http://localhost:3100/ready | Readiness endpoint |
| Alloy | http://localhost:12345 | Alloy component status |
| Spring Boot | http://localhost:8080/api/hello | Generates a metric and log |

`localhost` means the machine running Docker. From another computer, replace it
with the Docker host IP or DNS name, for example `http://192.168.0.10:3000`.
Compose publishes the ports on `0.0.0.0`, so they are reachable through any
Docker host network interface when the firewall allows the port.

In Grafana, open **Dashboards** and select **Monitoring Demo / Spring Boot
Monitoring Demo**. The provisioned dashboard displays HTTP request rate, JVM
memory, and `demo-app` logs. Grafana Explore also has provisioned `Prometheus`
and `Loki` data sources.

Direct dashboard URL:

```text
http://localhost:3000/d/spring-boot-monitoring-demo/spring-boot-monitoring-demo
```

To test queries manually in **Grafana > Explore**, select the matching data
source and run:

```text
Prometheus: demo_hello_requests_total
Loki:       {service="demo-app"}
```

## Network addresses

The default Compose stack runs every service on one Docker network. Containers
do not use `localhost` to call each other:

```text
Grafana    --> http://prometheus:9090
Grafana    --> http://loki:3100
Alloy      --> http://loki:3100/loki/api/v1/push
Prometheus --> http://demo-app:8080/actuator/prometheus
```

Docker resolves these service names internally. The containers can have
different IP addresses without configuration changes.

For a Loki server on another machine, create `.env` from `.env.example` and
replace both Loki URLs:

```dotenv
ALLOY_LOKI_URL=http://192.168.0.20:3100/loki/api/v1/push
GRAFANA_LOKI_URL=http://192.168.0.20:3100
```

For a Prometheus server on another machine, set:

```dotenv
GRAFANA_PROMETHEUS_URL=http://192.168.0.30:9090
```

If Grafana itself runs on another machine, add the Prometheus and Loki data
sources in that Grafana using URLs reachable from the Grafana server. Browser
reachability is not enough: Grafana performs the data source requests from its
own server.

## Generate and verify test results

```bash
chmod +x scripts/smoke-test.sh
./scripts/smoke-test.sh
```

The script generates ten successful requests and one intentional HTTP 500
response. It then prints:

- Prometheus target status for `up{job="demo-app"}`
- the custom `demo_hello_requests_total` metric
- recently collected Loki log entries from `{service="demo-app"}`

Useful manual checks:

```bash
curl http://localhost:8080/actuator/prometheus
curl http://localhost:9090/api/v1/targets
curl http://localhost:3100/ready
docker compose logs --tail=50 alloy
```

## Stop or reset

Stop containers while keeping monitoring data:

```bash
docker compose down
```

Delete containers and all locally collected monitoring data:

```bash
docker compose down -v
```
