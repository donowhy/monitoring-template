# 운영 문서 인덱스

이 문서는 현재 Docker Compose 예제를 이해하고, 이후 별도 서버 또는
Kubernetes 환경으로 확장하기 위한 출발점입니다.

## 권장 읽기 순서

| 순서 | 문서 | 핵심 내용 |
| --- | --- | --- |
| 1 | [아키텍처와 데이터 흐름](01-architecture.md) | 각 컴포넌트의 책임과 데이터 이동 경로 |
| 2 | [네트워크와 외부 IP 구성](02-networking.md) | `localhost`, Docker DNS, 외부 서버 URL 구분 |
| 3 | [Prometheus 운영 기초](03-prometheus.md) | pull 방식 메트릭 수집, PromQL, cardinality |
| 4 | [Loki 운영 기초](04-loki.md) | 로그 수집, label 설계, 보존 기간 |
| 5 | [Alloy 운영 기초](05-alloy.md) | Docker 로그 discovery와 전달 실패 점검 |
| 6 | [Grafana 운영 기초](06-grafana.md) | 데이터소스, 대시보드, 보안 |
| 7 | [Spring Boot 관측 설정](07-spring-boot.md) | Actuator, Micrometer, 애플리케이션 로그 |
| 8 | [운영 체크리스트와 장애 대응](08-operations.md) | 일상 점검과 장애 진단 순서 |
| 9 | [보안과 인증](09-security.md) | Grafana 계정, Loki gateway, TLS, secret |
| 10 | [보존 기간과 저장소](10-retention-and-storage.md) | 디스크 용량, retention, object storage |
| 11 | [알림 설계](11-alerting.md) | 증상 기반 알림과 수신 경로 |
| 12 | [백업과 복구](12-backup-and-restore.md) | 설정, Grafana DB, 데이터 복구 범위 |
| 13 | [운영 배포 전환](13-production-deployment.md) | Compose와 운영 환경의 차이 |
| 14 | [모니터링 스택 자체 모니터링](14-monitoring-the-monitoring-stack.md) | 수집 계층의 상태 감시 |
| 15 | [Label과 metric 규칙](15-label-and-metric-conventions.md) | cardinality를 통제하는 규칙 |
| 16 | [장애 대응 Runbook](16-runbook.md) | 장애 유형별 확인 및 복구 절차 |
| 17 | [OpenTelemetry와 Tempo](17-opentelemetry-and-tempo.md) | trace 수집, OTLP, Tempo 조회 |
| 18 | [Alertmanager 운영](18-alertmanager.md) | alert rule, routing, silence |

## 이 저장소에서 바로 확인할 항목

```bash
docker compose ps
./scripts/smoke-test.sh
curl http://localhost:3100/ready
curl http://localhost:9090/api/v1/targets
curl http://localhost:3200/ready
curl http://localhost:13133
curl http://localhost:9093/-/ready
```

Grafana는 http://localhost:3000 에서 확인합니다. 계정은 `.env`에 지정합니다.
