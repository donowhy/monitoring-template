# Monitoring Template

Grafana, Alloy, Prometheus, Loki와 Spring Boot 예제 애플리케이션을 Docker
Compose로 실행하는 로컬 모니터링 학습용 저장소입니다.

## 구성

```text
Spring Boot /actuator/prometheus --> Prometheus --> Grafana
Spring Boot Docker logs          --> Alloy --> Loki --> Grafana
```

## 빠른 시작

사전 요구 사항:

- Docker와 Docker Compose 플러그인
- `curl`

```bash
docker compose up --build -d
docker compose ps
./scripts/smoke-test.sh
```

첫 빌드는 이미지와 Java 의존성을 다운로드하므로 시간이 걸릴 수 있습니다.

## 접속 주소

| 서비스 | 주소 | 용도 |
| --- | --- | --- |
| Grafana | http://localhost:3000 | 대시보드와 Explore, `admin` / `admin` |
| Prometheus | http://localhost:9090 | PromQL 실행과 target 확인 |
| Loki | http://localhost:3100/ready | Loki readiness 확인 |
| Alloy | http://localhost:12345 | Alloy 컴포넌트 상태 확인 |
| Spring Boot | http://localhost:8080/api/hello | 테스트 로그와 메트릭 생성 |

다른 PC에서 접근할 때는 `localhost` 대신 Docker 호스트의 IP 또는 DNS 이름을
사용합니다. 예: `http://192.168.0.10:3000`

Grafana 대시보드:

```text
http://localhost:3000/d/spring-boot-monitoring-demo/spring-boot-monitoring-demo
```

## 외부 서버 연결

Loki 또는 Prometheus가 다른 서버에 있으면 환경변수로 주소를 변경합니다.

```bash
cp .env.example .env
```

```dotenv
ALLOY_LOKI_URL=http://192.168.0.20:3100/loki/api/v1/push
GRAFANA_LOKI_URL=http://192.168.0.20:3100
GRAFANA_PROMETHEUS_URL=http://192.168.0.30:9090
```

설정 변경 후 컨테이너를 다시 생성합니다.

```bash
docker compose up -d --force-recreate alloy grafana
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

## 종료

데이터를 유지하면서 종료:

```bash
docker compose down
```

볼륨을 포함해 모든 로컬 데이터를 삭제:

```bash
docker compose down -v
```
