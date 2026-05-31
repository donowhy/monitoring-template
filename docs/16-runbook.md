# 장애 대응 Runbook

## 공통 시작점

```bash
docker compose ps
./scripts/smoke-test.sh
docker compose logs --tail=100 alloy loki-gateway loki prometheus grafana \
  tempo otel-collector alertmanager
```

장애 시각, 영향 범위, 최근 배포 또는 설정 변경을 먼저 기록합니다.

## 로그가 보이지 않음

```bash
curl http://localhost:3100/ready
set -a && . ./.env && set +a
curl -i http://localhost:3100/loki/api/v1/labels
curl -u "$LOKI_BASIC_AUTH_USERNAME:$LOKI_BASIC_AUTH_PASSWORD" \
  http://localhost:3100/loki/api/v1/labels
docker compose logs --tail=100 alloy loki-gateway loki
```

기대 결과:

- readiness: `200`
- 무인증 API: `401`
- 인증 API: `200`
- gateway의 Alloy push: `204`

## 메트릭이 보이지 않음

```bash
curl http://localhost:8080/actuator/prometheus
curl http://localhost:9090/api/v1/query?query=up
docker compose logs --tail=100 prometheus demo-app
```

`up{job="demo-app"} == 0`이면 endpoint, 네트워크, 애플리케이션 상태를
순서대로 확인합니다.

## Grafana에서만 데이터가 보이지 않음

```bash
curl http://localhost:3000/api/health
docker compose logs --tail=100 grafana
```

Prometheus와 Loki API는 정상인데 Grafana만 실패하면 데이터소스 URL과 자격
증명 provisioning을 확인합니다.

## 인증 정보를 변경함

```bash
docker compose up -d --force-recreate loki-gateway alloy grafana
./scripts/smoke-test.sh
```

Grafana volume이 이미 생성된 후 관리자 비밀번호를 변경했다면 Grafana CLI
또는 UI에서 기존 관리자 비밀번호도 변경해야 합니다.

## Trace가 보이지 않음

```bash
curl http://localhost:13133
curl http://localhost:3200/ready
curl --get http://localhost:3200/api/search \
  --data-urlencode 'q={ resource.service.name = "demo-app" }'
docker compose logs --tail=100 demo-app otel-collector tempo
```

## Alert가 보이지 않음

```bash
curl http://localhost:8080/api/fail
curl http://localhost:9090/api/v1/rules
curl http://localhost:9090/api/v1/alerts
curl http://localhost:9093/api/v2/alerts
docker compose logs --tail=100 prometheus alertmanager
```

