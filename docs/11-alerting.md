# 알림 설계

## 원칙

알림은 원인 후보가 아니라 사용자 영향과 운영 조치가 필요한 증상을 기준으로
만듭니다. 모든 경고를 즉시 호출로 연결하면 중요한 알림을 놓치기 쉽습니다.

## 처음 추가할 알림

| 알림 | 예시 조건 | 의미 |
| --- | --- | --- |
| TargetDown | `up{job="demo-app"} == 0` | 애플리케이션 scrape 실패 |
| HighErrorRate | 5xx 응답 비율 임계치 초과 | 사용자 오류 증가 |
| HighLatency | 응답 시간 percentile 임계치 초과 | 서비스 지연 |
| DiskPressure | 저장소 여유 공간 부족 | 메트릭 또는 로그 유실 위험 |
| NoRecentLogs | 최근 로그 유입 없음 | Alloy 또는 Loki 경로 이상 |

## 알림 구성 요소

- Prometheus rule: 메트릭 기반 조건
- Alertmanager 또는 Grafana Alerting: 그룹화, silence, 전달
- Slack, 이메일, 호출 시스템: 실제 수신 채널

현재 예제는 `GET /api/fail` 호출 후 `DemoAppIntentionalError`를 firing 상태로
만듭니다. Alertmanager UI와 API에서 직접 확인할 수 있습니다.

```bash
curl http://localhost:8080/api/fail
curl http://localhost:9093/api/v2/alerts
```

데모 rule은 확인 편의를 위해 누적 500 counter가 하나라도 있으면 firing됩니다.
운영에서는 일반적으로 시간 구간별 오류율을 사용합니다.

```promql
sum(rate(http_server_requests_seconds_count{status=~"5.."}[5m]))
/
sum(rate(http_server_requests_seconds_count[5m]))
```

## 운영 전에 정할 내용

- 경고와 긴급 알림의 기준
- 담당 팀과 escalation 경로
- 야간 호출 여부
- silence 승인 절차
- 모든 알림에 연결할 runbook URL
