# 아키텍처와 데이터 흐름

## 전체 구조

```text
                        +----------------+
                        |    Grafana     |
                        | dashboard/UI   |
                        +-------+--------+
                                |
                  +-------------+-------------+
                  |                           |
                  v                           v
          +---------------+           +---------------+
          |  Prometheus   |           | Loki gateway  |
          | metrics store |           | basic auth    |
          +-------+-------+           +-------+-------+
                  ^                           ^
                  | scrape                    | push
                  |                           |
          +-------+-------+           +-------+-------+
          |  Spring Boot  |           |     Alloy     |
          |   Actuator    |           | Docker logs   |
          +---------------+           +-------+-------+
                                              ^
                                              |
                                      Spring Boot stdout

Loki gateway --> Loki logs store

Spring Boot --> OTLP HTTP --> OTEL Collector --> OTLP gRPC --> Tempo
Prometheus --> firing alerts --> Alertmanager
```

## 컴포넌트 책임

| 컴포넌트 | 책임 | 이 저장소의 설정 |
| --- | --- | --- |
| Spring Boot | 메트릭 endpoint와 로그 생성 | `demo-app/` |
| Prometheus | 주기적으로 endpoint를 scrape하고 시계열 저장 | `prometheus/prometheus.yml` |
| Alloy | Docker 로그를 발견하고 Loki로 전달 | `alloy/config.alloy` |
| Loki | label 기반으로 로그 저장 및 조회 | `loki/loki-config.yml` |
| Loki gateway | 외부 Loki API에 basic auth 적용 | `loki-gateway/` |
| Grafana | Prometheus와 Loki 데이터를 시각화 | `grafana/` |
| Tempo | trace 저장과 TraceQL 검색 | `tempo/tempo.yml` |
| OTEL Collector | OTLP trace 수신, 처리, Tempo 전달 | `otel-collector/config.yml` |
| Alertmanager | firing alert 그룹화, silence, 외부 전달 | `alertmanager/alertmanager.yml` |

## 운영에서 중요한 구분

메트릭, 로그, trace는 목적이 다릅니다.

- 메트릭은 수치의 추세와 알림 판단에 적합합니다.
- 로그는 개별 요청이나 오류의 상세 원인 분석에 적합합니다.
- trace는 요청이 여러 컴포넌트를 통과하는 경로와 지연 분석에 적합합니다.
- Grafana는 데이터를 직접 보관하지 않습니다. 데이터소스에 질의합니다.
- Alloy는 로그 저장소가 아닙니다. 수집과 전달을 담당합니다.
- Loki 원본 포트는 외부에 공개하지 않습니다. gateway를 통해 접근합니다.
- Alertmanager는 메트릭을 직접 평가하지 않습니다. Prometheus의 alert를 받습니다.

장애 분석은 일반적으로 Grafana 메트릭으로 이상 시점을 찾고, 같은 시간대의
Loki 로그를 조회하는 순서로 진행합니다.
