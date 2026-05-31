# Label과 metric 규칙

## 목적

metric과 로그 label 규칙이 없으면 검색이 어려워지고 cardinality가 빠르게
증가합니다. 서비스 추가 전에 공통 규칙을 정하세요.

## 권장 label

```text
service
environment
namespace
cluster
region
```

## 피해야 할 label

```text
request_id
trace_id
user_id
timestamp
full_url
error_message
```

값이 계속 늘어나는 항목은 로그 본문이나 trace attribute로 남깁니다.

## Metric 이름

- 단위와 목적을 이름에 반영합니다.
- 누적 counter는 `_total` suffix를 사용합니다.
- 팀별로 같은 의미의 metric 이름을 통일합니다.
- dashboard 추가 전에 PromQL로 실제 series 수를 확인합니다.

## 변경 검토 질문

1. 이 label의 값은 최대 몇 종류인가?
2. 서비스 인스턴스 수와 곱하면 series가 몇 개인가?
3. 검색 편의를 위해 저장 비용을 지나치게 늘리고 있지 않은가?

