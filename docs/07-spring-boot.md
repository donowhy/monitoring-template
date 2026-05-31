# Spring Boot 관측 설정

## Actuator와 Micrometer

예제 애플리케이션은 Spring Boot Actuator와 Prometheus registry를 사용합니다.

```groovy
implementation 'org.springframework.boot:spring-boot-starter-actuator'
runtimeOnly 'io.micrometer:micrometer-registry-prometheus'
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

테스트 호출:

```bash
curl http://localhost:8080/api/hello
curl http://localhost:8080/api/fail
```

