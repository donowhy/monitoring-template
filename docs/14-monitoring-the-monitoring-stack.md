# 모니터링 스택 자체 모니터링

## 필요한 이유

애플리케이션이 정상이어도 수집 계층이 실패하면 대시보드는 조용히 비게
됩니다. Prometheus, Loki, Alloy, Grafana 자체 상태도 감시해야 합니다.

## 기본 점검 대상

| 컴포넌트 | 점검 내용 |
| --- | --- |
| Prometheus | target down, scrape 실패, TSDB 디스크 |
| Loki | readiness, push 오류, 조회 오류, 저장소 용량 |
| Loki gateway | `401`, `5xx`, upstream 연결 실패 |
| Alloy | discovery 대상 수, Loki write 실패, 전송 지연 |
| Grafana | health API, 데이터소스 조회 실패 |
| Tempo | readiness, trace 수신 실패, 저장소 용량 |
| OTEL Collector | health, exporter 실패, queue 또는 drop |
| Alertmanager | readiness, firing alert, receiver 전달 실패 |

## 현재 예제에서 확인

```bash
docker compose ps
curl http://localhost:3100/ready
curl http://localhost:3000/api/health
curl http://localhost:3200/ready
curl http://localhost:13133
curl http://localhost:9093/-/ready
docker compose logs --tail=100 alloy loki loki-gateway grafana prometheus \
  tempo otel-collector alertmanager
```

운영에서는 이 점검을 수동 명령에만 의존하지 말고 알림으로 구성합니다.
