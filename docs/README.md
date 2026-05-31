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

## 이 저장소에서 바로 확인할 항목

```bash
docker compose ps
./scripts/smoke-test.sh
curl http://localhost:3100/ready
curl http://localhost:9090/api/v1/targets
```

Grafana는 http://localhost:3000 에서 확인합니다. 초기 계정은
`admin` / `admin`입니다.

