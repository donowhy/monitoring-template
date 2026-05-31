# Alertmanager 운영

## 데이터 흐름

```text
Spring Boot metrics
  -> Prometheus scrape
  -> Prometheus alert rule evaluation
  -> Alertmanager
  -> receiver
```

Prometheus가 alert 조건을 평가하고 Alertmanager는 그룹화, silence, inhibit,
receiver 전달을 담당합니다.

## 현재 데모

```bash
curl http://localhost:8080/api/fail
curl http://localhost:9093/api/v2/alerts
```

`DemoAppIntentionalError`가 firing 상태로 표시됩니다. Alertmanager UI는
http://localhost:9093 에서 확인합니다.

현재 receiver는 외부 메시지를 보내지 않는 `local-web-ui`입니다. 운영에서는
Slack, 이메일, PagerDuty 같은 receiver를 구성합니다.

## 운영에서 중요한 항목

- `group_by`: 같은 장애를 하나의 알림 묶음으로 관리
- `group_wait`: 유사 alert를 기다렸다가 묶어서 전송
- `repeat_interval`: 미해결 장애 반복 알림 간격
- silence: 계획 작업 동안 알림 억제
- inhibit: 상위 장애 발생 시 파생 alert 억제

Alertmanager UI와 API는 현재 인증 없이 노출됩니다. 운영에서는 내부
네트워크로 제한하거나 인증 proxy와 TLS를 적용합니다.

