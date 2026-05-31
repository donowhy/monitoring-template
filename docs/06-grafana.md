# Grafana 운영 기초

## 역할

Grafana는 Prometheus와 Loki에 질의하고 결과를 시각화합니다. Grafana 자체가
메트릭이나 로그의 원본 저장소는 아닙니다.

현재 예제는 시작 시 다음 항목을 자동 등록합니다.

- Prometheus 데이터소스
- Loki 데이터소스
- Tempo 데이터소스
- `Spring Boot Monitoring Demo` 대시보드

대시보드:

```text
http://localhost:3000/d/spring-boot-monitoring-demo/spring-boot-monitoring-demo
```

## 데이터소스 URL

Grafana 데이터소스 요청은 사용자 브라우저가 아니라 Grafana 서버에서
실행됩니다.

```text
Grafana 컨테이너 -> http://prometheus:9090
Grafana 컨테이너 -> http://loki-gateway:8080
Grafana 컨테이너 -> http://tempo:3200
```

Grafana를 별도 서버로 이동하면 그 서버에서 접근 가능한 URL로 변경해야
합니다.

## Explore 사용

Grafana의 **Explore** 메뉴에서 빠르게 데이터를 확인할 수 있습니다.

Prometheus:

```promql
up{job="demo-app"}
demo_hello_requests_total
```

Loki:

```logql
{service="demo-app"}
```

Tempo:

```traceql
{ resource.service.name = "demo-app" }
```

Tempo 데이터소스에는 Loki와 Prometheus 연결 정보가 포함됩니다. trace에서
같은 시간대의 로그와 관련 메트릭으로 이동할 수 있습니다.

## 운영 보안

관리자 계정은 `.env`로 주입합니다. 예제 값을 그대로 사용하지 마세요.

- 관리자 비밀번호 변경
- 익명 접근 비활성화
- 필요한 경우 OAuth 또는 SSO 연동
- HTTPS 적용
- 대시보드와 데이터소스 provisioning 파일을 Git으로 관리
