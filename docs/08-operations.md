# 운영 체크리스트와 장애 대응

## 일상 점검

```bash
docker compose ps
curl http://localhost:3100/ready
curl http://localhost:9090/api/v1/query?query=up
curl http://localhost:3200/ready
curl http://localhost:13133
curl http://localhost:9093/-/ready
./scripts/smoke-test.sh
```

Grafana에서 다음 항목도 확인합니다.

- 대시보드 패널에 데이터가 표시되는지 확인
- Prometheus `up{job="demo-app"}` 값이 `1`인지 확인
- Loki `{service="demo-app"}` 로그가 최근 시각까지 들어오는지 확인
- Tempo `{ resource.service.name = "demo-app" }` trace가 조회되는지 확인
- Alertmanager UI에 의도한 firing alert만 존재하는지 확인

## 변경 후 재적용

Compose 또는 환경변수 변경:

```bash
docker compose up -d
```

Grafana, Alloy 또는 Loki gateway 환경변수를 변경한 경우 컨테이너를 다시
생성합니다.

```bash
docker compose up -d --force-recreate loki-gateway alloy grafana
```

## 장애 진단 순서

### Grafana에서 메트릭이 보이지 않음

```bash
curl http://localhost:9090/api/v1/query?query=up
curl http://localhost:8080/actuator/prometheus
docker compose logs --tail=100 prometheus
```

Prometheus target이 down이면 Spring Boot 상태와 네트워크를 확인합니다.
Prometheus에는 데이터가 있는데 Grafana에 없다면 Grafana 데이터소스 URL과
PromQL을 확인합니다.

### Grafana에서 로그가 보이지 않음

```bash
curl http://localhost:3100/ready
set -a && . ./.env && set +a
curl -u "$LOKI_BASIC_AUTH_USERNAME:$LOKI_BASIC_AUTH_PASSWORD" \
  http://localhost:3100/loki/api/v1/labels
docker compose logs --tail=100 loki-gateway
docker compose logs --tail=100 alloy
docker compose logs --tail=100 loki
```

Loki readiness, Alloy discovery 대상, `ALLOY_LOKI_URL`, Grafana Loki
데이터소스 URL 순서로 확인합니다.

### 외부 PC에서 UI에 접근할 수 없음

```bash
docker compose ps
```

포트가 `0.0.0.0:3000->3000/tcp`처럼 공개되었는지 확인합니다. 그 다음 Docker
호스트 방화벽, 클라우드 보안 그룹, 라우팅을 확인합니다.

### Trace가 보이지 않음

```bash
curl http://localhost:13133
curl http://localhost:3200/ready
docker compose logs --tail=100 demo-app otel-collector tempo
```

Spring Boot OTLP endpoint, Collector receiver, Collector exporter, Tempo
readiness 순서로 확인합니다.

### Alertmanager에 alert가 보이지 않음

```bash
curl http://localhost:9090/api/v1/rules
curl http://localhost:9090/api/v1/alerts
curl http://localhost:9093/api/v2/alerts
docker compose logs --tail=100 prometheus alertmanager
```

## 데이터 초기화

```bash
docker compose down -v
docker compose up --build -d
```

`down -v`는 Prometheus, Loki, Grafana 데이터를 삭제합니다. 운영 데이터가
있는 환경에서는 실행하지 마세요.

## 운영 전 반드시 바꿀 항목

- Grafana 기본 관리자 비밀번호
- Loki gateway basic auth 계정과 비밀번호
- Grafana, Prometheus, Loki 외부 노출 정책
- TLS와 인증 방식
- Prometheus와 Loki 보존 기간
- Loki object storage와 백업 정책
- 알림 규칙과 알림 수신 채널
- 서비스별 label 정책과 cardinality 점검
