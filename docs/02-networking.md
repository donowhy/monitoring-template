# 네트워크와 외부 IP 구성

## 세 종류의 주소

주소를 설정할 때는 호출 주체를 먼저 확인해야 합니다.

| 호출 주체 | 목적지 | 기본 주소 |
| --- | --- | --- |
| 사용자 브라우저 | Grafana | `http://Docker호스트IP:3000` |
| Grafana 컨테이너 | Loki gateway | `http://loki-gateway:8080` |
| Grafana 컨테이너 | Prometheus 컨테이너 | `http://prometheus:9090` |
| Alloy 컨테이너 | Loki gateway | `http://loki-gateway:8080/loki/api/v1/push` |
| Prometheus 컨테이너 | Spring Boot 컨테이너 | `http://demo-app:8080/actuator/prometheus` |
| Spring Boot 컨테이너 | OTEL Collector | `http://otel-collector:4318/v1/traces` |
| OTEL Collector | Tempo | `tempo:4317` |
| Grafana 컨테이너 | Tempo | `http://tempo:3200` |
| Prometheus 컨테이너 | Alertmanager | `http://alertmanager:9093` |

Docker Compose 내부에서는 IP 대신 서비스 이름을 DNS 이름으로 사용합니다.
컨테이너 IP가 재기동마다 바뀌어도 설정 변경이 필요 없습니다.

## `localhost`를 주의해야 하는 이유

`localhost`는 항상 현재 요청을 실행하는 프로세스 자신을 의미합니다.

- 브라우저에서 `localhost:3000`: 브라우저를 실행한 PC의 포트
- Grafana 컨테이너에서 `localhost:3100`: Grafana 컨테이너 자신의 포트
- Alloy 컨테이너에서 `localhost:3100`: Alloy 컨테이너 자신의 포트

따라서 Grafana 데이터소스에 `http://localhost:3100`을 넣으면, Grafana와
Loki가 같은 컨테이너가 아닌 이상 실패합니다.

외부에 공개되는 `3100` 포트는 Loki 원본이 아니라 인증 gateway입니다. Loki
원본 `3100` 포트는 Docker 네트워크 내부에서만 접근할 수 있습니다.

## 외부 Loki와 Prometheus

`.env.example`을 복사하여 실제 서버 주소를 지정합니다.

```bash
cp .env.example .env
```

```dotenv
ALLOY_LOKI_URL=http://192.168.0.20:3100/loki/api/v1/push
GRAFANA_LOKI_URL=http://192.168.0.20:3100
GRAFANA_PROMETHEUS_URL=http://192.168.0.30:9090
GRAFANA_TEMPO_URL=http://192.168.0.40:3200
OTEL_TRACING_ENDPOINT=http://192.168.0.50:4318/v1/traces
```

Grafana가 별도 서버에 있다면 데이터소스 URL은 사용자 PC가 아니라 Grafana
서버에서 접근 가능한 주소여야 합니다.

## 운영 환경 체크리스트

- 필요한 포트만 방화벽에서 허용합니다.
- 공용 네트워크에 Grafana, Prometheus, Loki gateway를 TLS 없이 노출하지 않습니다.
- OTLP `4317`, `4318`, Tempo `3200`, Alertmanager `9093`도 학습용 외에는
  공용 네트워크에 직접 노출하지 않습니다.
- 가능하면 DNS 이름과 TLS를 사용합니다.
- Docker Compose 예제의 `0.0.0.0` 포트 공개는 학습용입니다.
