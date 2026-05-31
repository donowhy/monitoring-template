# Prometheus 운영 기초

## 역할

Prometheus는 target의 HTTP endpoint를 주기적으로 호출하는 pull 방식
모니터링 시스템입니다. 현재 설정은 5초마다 Spring Boot의
`/actuator/prometheus`를 수집합니다.

```yaml
- job_name: demo-app
  metrics_path: /actuator/prometheus
  static_configs:
    - targets: ["demo-app:8080"]
```

## 먼저 확인할 화면과 쿼리

Target 상태:

```text
http://localhost:9090/targets
```

기본 확인 쿼리:

```promql
up{job="demo-app"}
demo_hello_requests_total
sum(rate(http_server_requests_seconds_count{job="demo-app"}[1m]))
sum(jvm_memory_used_bytes{job="demo-app"})
```

`up=1`이면 마지막 scrape가 성공한 것입니다. `up=0`이면 네트워크, endpoint,
애플리케이션 상태를 순서대로 확인합니다.

## 운영에서 알아야 할 내용

### Cardinality

label 조합 수가 많아질수록 저장 공간과 메모리 사용량이 증가합니다.

사용자 ID, 요청 ID, 전체 URL처럼 값의 종류가 계속 늘어나는 데이터를 metric
label로 사용하지 마세요. 이런 값은 로그에 기록하는 편이 적절합니다.

### Counter와 Gauge

- Counter: 요청 수처럼 누적 증가하는 값. 일반적으로 `rate()`와 함께 조회
- Gauge: 메모리 사용량처럼 오르내릴 수 있는 현재 값
- Histogram: 응답 시간 분포와 percentile 계산에 사용

### 보존과 용량

현재 예제는 Prometheus 기본 보존 기간을 사용합니다. 운영에서는 보존 기간,
디스크 사용량, 백업 또는 장기 저장소 연계를 명시적으로 설계해야 합니다.

## 장애 확인

```bash
curl http://localhost:9090/api/v1/targets
curl http://localhost:8080/actuator/prometheus
docker compose logs --tail=100 prometheus
```

