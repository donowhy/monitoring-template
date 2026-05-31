# Monitoring Template

Grafana, Alloy, Prometheus, Loki, Tempo, OpenTelemetry Collector,
Alertmanager와 Spring Boot 예제 애플리케이션을 Docker Compose로 실행하는
로컬 모니터링 학습용 저장소입니다.

## 구성

```text
Spring Boot /actuator/prometheus --> Prometheus --> Grafana
Spring Boot Docker logs          --> Alloy --> Loki gateway --> Loki
Spring Boot OTLP traces          --> OTEL Collector --> Tempo --> Grafana
Prometheus alert rules           --> Alertmanager
Grafana                          --> Loki gateway --> Loki
```

## 빠른 시작

사전 요구 사항:

- Docker와 Docker Compose 플러그인
- `curl`

```bash
cp .env.example .env
# .env의 계정과 비밀번호를 변경
docker compose up --build -d
docker compose ps
./scripts/smoke-test.sh
```

첫 빌드는 이미지와 Java 의존성을 다운로드하므로 시간이 걸릴 수 있습니다.

## 접속 주소

| 서비스 | 주소 | 용도 |
| --- | --- | --- |
| Grafana | http://localhost:3000 | 대시보드와 Explore, `.env` 계정 사용 |
| Prometheus | http://localhost:9090 | PromQL 실행과 target 확인 |
| Loki | http://localhost:3100/ready | Loki readiness 확인 |
| Alloy | http://localhost:12345 | Alloy 컴포넌트 상태 확인 |
| Tempo | http://localhost:3200/ready | Tempo readiness와 trace API |
| OTEL Collector | http://localhost:13133 | Collector health 확인 |
| Alertmanager | http://localhost:9093 | firing alert와 silence 확인 |
| Spring Boot | http://localhost:8080/api/hello | 테스트 로그와 메트릭 생성 |

다른 PC에서 접근할 때는 `localhost` 대신 Docker 호스트의 IP 또는 DNS 이름을
사용합니다. 예: `http://192.168.0.10:3000`

Grafana 대시보드:

```text
http://localhost:3000/d/spring-boot-monitoring-demo/spring-boot-monitoring-demo
```

## 외부 서버 연결

`.env`는 Git에 포함되지 않습니다. Grafana와 Loki gateway의 계정 정보를
설정하고, 외부 서버를 사용하면 URL도 변경합니다.

```bash
cp .env.example .env
```

```dotenv
GF_SECURITY_ADMIN_USER=replace-me
GF_SECURITY_ADMIN_PASSWORD=replace-with-a-strong-password
LOKI_BASIC_AUTH_USERNAME=replace-me
LOKI_BASIC_AUTH_PASSWORD=replace-with-a-strong-password
ALLOY_LOKI_URL=http://192.168.0.20:3100/loki/api/v1/push
GRAFANA_LOKI_URL=http://192.168.0.20:3100
GRAFANA_PROMETHEUS_URL=http://192.168.0.30:9090
GRAFANA_TEMPO_URL=http://192.168.0.40:3200
OTEL_TRACING_ENDPOINT=http://192.168.0.50:4318/v1/traces
```

설정 변경 후 컨테이너를 다시 생성합니다.

```bash
docker compose up -d --force-recreate loki-gateway alloy grafana
```

## 문서

운영 전에 [문서 인덱스](docs/README.md)를 확인하세요.

- [아키텍처와 데이터 흐름](docs/01-architecture.md)
- [네트워크와 외부 IP 구성](docs/02-networking.md)
- [Prometheus 운영 기초](docs/03-prometheus.md)
- [Loki 운영 기초](docs/04-loki.md)
- [Alloy 운영 기초](docs/05-alloy.md)
- [Grafana 운영 기초](docs/06-grafana.md)
- [Spring Boot 관측 설정](docs/07-spring-boot.md)
- [운영 체크리스트와 장애 대응](docs/08-operations.md)
- [보안과 인증](docs/09-security.md)
- [보존 기간과 저장소](docs/10-retention-and-storage.md)
- [알림 설계](docs/11-alerting.md)
- [백업과 복구](docs/12-backup-and-restore.md)
- [운영 배포 전환](docs/13-production-deployment.md)
- [모니터링 스택 자체 모니터링](docs/14-monitoring-the-monitoring-stack.md)
- [Label과 metric 규칙](docs/15-label-and-metric-conventions.md)
- [장애 대응 Runbook](docs/16-runbook.md)
- [OpenTelemetry와 Tempo](docs/17-opentelemetry-and-tempo.md)
- [Alertmanager 운영](docs/18-alertmanager.md)

## 종료

데이터를 유지하면서 종료:

```bash
docker compose down
```

볼륨을 포함해 모든 로컬 데이터를 삭제:

```bash
docker compose down -v
```
