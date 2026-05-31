# Loki 운영 기초

## 역할

Loki는 로그 본문 전체를 인덱싱하는 대신 label을 중심으로 로그를 저장하고
검색합니다. 현재 예제에서는 Alloy가 `demo-app` 컨테이너의 로그를 인증
gateway를 통해 Loki로 전송합니다.

기본 LogQL:

```logql
{service="demo-app"}
{service="demo-app"} |= "Handled hello request"
{service="demo-app"} |= "ERROR"
```

## Label 설계

좋은 label은 값의 종류가 제한적입니다.

```text
service=demo-app
environment=production
namespace=backend
```

다음 값은 label로 사용하지 않는 편이 좋습니다.

```text
request_id
user_id
timestamp
full_url
```

값의 종류가 너무 많으면 stream 수가 증가하여 메모리와 인덱스 비용이 커집니다.
상세 값은 로그 본문에 남기고 검색 필터로 사용하세요.

## 현재 저장 방식

이 예제는 단일 인스턴스 학습용 구성입니다.

- Loki 자체 `auth_enabled: false`, 외부 접근은 gateway basic auth 적용
- 파일시스템 기반 chunk 저장
- 단일 replica
- Docker volume에 데이터 보관

운영 환경에서는 인증, object storage, 보존 기간, compactor, 백업 정책을
별도로 설계해야 합니다.

## 장애 확인

```bash
curl http://localhost:3100/ready
curl -u "$LOKI_BASIC_AUTH_USERNAME:$LOKI_BASIC_AUTH_PASSWORD" \
  http://localhost:3100/loki/api/v1/labels
docker compose logs --tail=100 loki
docker compose logs --tail=100 loki-gateway
docker compose logs --tail=100 alloy
```

readiness가 실패하면 Loki 자체 상태를 먼저 확인합니다. readiness는 정상인데
로그가 없다면 Alloy의 discovery 대상, label, Loki push URL을 확인합니다.
