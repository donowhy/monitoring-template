# OpenTelemetry와 Tempo

## 데이터 흐름

```text
Spring Boot
  -> OTLP HTTP :4318
  -> OpenTelemetry Collector
  -> OTLP gRPC :4317
  -> Tempo
  -> Grafana Explore
```

OpenTelemetry Collector는 telemetry 수신, 처리, 전달을 분리합니다. Tempo는
trace 저장과 TraceQL 검색을 담당합니다.

## 왜 Collector를 두는가

애플리케이션이 Tempo에 직접 연결할 수도 있지만 Collector를 두면 다음 작업을
애플리케이션 변경 없이 적용하기 쉽습니다.

- batch 처리
- retry와 queue
- attribute 정리
- sampling
- 여러 backend로 fan-out

## 확인 방법

Collector health:

```bash
curl http://localhost:13133
```

Tempo readiness:

```bash
curl http://localhost:3200/ready
```

TraceQL 검색:

```bash
curl --get http://localhost:3200/api/search \
  --data-urlencode 'q={ resource.service.name = "demo-app" }'
```

Grafana Explore에서 `Tempo` 데이터소스를 선택하고 같은 TraceQL을 실행할 수도
있습니다.

## Sampling

현재 예제는 검증을 위해 모든 요청을 수집합니다. 운영에서는 요청량, 저장
비용, 조사 필요성을 기준으로 sampling 비율을 정합니다. 오류나 느린 요청을
우선 보존하려면 Collector에서 tail sampling을 검토합니다.

