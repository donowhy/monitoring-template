# Spring Boot 관측 설정

## Actuator와 Micrometer

예제 애플리케이션은 Spring Boot Actuator와 Prometheus registry를 사용합니다.

```groovy
implementation 'org.springframework.boot:spring-boot-starter-actuator'
runtimeOnly 'io.micrometer:micrometer-registry-prometheus'
implementation 'io.micrometer:micrometer-tracing-bridge-otel'
runtimeOnly 'io.opentelemetry:opentelemetry-exporter-otlp'
```

Prometheus endpoint:

```text
http://localhost:8080/actuator/prometheus
```

## Endpoint 노출 범위

현재 설정은 학습에 필요한 endpoint만 공개합니다.

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,info,prometheus
```

운영에서는 `env`, `beans`, `configprops`처럼 민감한 정보를 포함할 수 있는
endpoint를 외부에 공개하지 마세요. 관리 endpoint를 별도 포트나 내부
네트워크에 배치하는 것도 고려합니다.

## 커스텀 메트릭

`GET /api/hello`를 호출하면 다음 counter가 증가합니다.

```promql
demo_hello_requests_total
```

커스텀 metric 이름은 서비스 간 일관성을 유지하고, label에는 cardinality가
높은 값을 넣지 않습니다.

## 로그

애플리케이션 로그는 stdout으로 출력합니다. 컨테이너 환경에서는 파일에 직접
저장하는 것보다 stdout으로 출력하고 Alloy 같은 에이전트가 수집하도록
구성하는 편이 관리하기 쉽습니다.

OTEL tracing을 활성화하면 Spring Boot 로그에도 trace ID와 span ID가 포함됩니다.
로그와 trace를 함께 조회할 때 동일 요청을 연결하는 기준으로 사용합니다.

## Trace 전송

Spring Boot는 OTLP HTTP로 Collector에 trace를 전송합니다.

```text
http://otel-collector:4318/v1/traces
```

학습을 위해 sampling 확률은 `1.0`입니다. 운영에서는 트래픽과 비용을 고려해
head sampling 또는 Collector 기반 tail sampling을 설계합니다.

테스트 호출:

```bash
curl http://localhost:8080/api/hello
curl http://localhost:8080/api/fail
```
