# 보안과 인증

## 현재 구조

Loki는 자체 인증 계층을 포함하지 않습니다. 이 저장소는 `loki-gateway` nginx
reverse proxy에서 basic auth를 적용합니다.

```text
Alloy   -- basic auth --> Loki gateway --> Loki
Grafana -- basic auth --> Loki gateway --> Loki
외부 API -- basic auth --> Loki gateway --> Loki
```

Loki 원본 포트는 Docker 호스트에 공개하지 않습니다. 외부에서는 gateway의
`3100` 포트만 접근할 수 있습니다.

## Secret 관리

```bash
cp .env.example .env
```

`.env`의 예제 값을 변경하세요. `.env`는 Git에 commit하지 않습니다. 운영
환경에서는 Docker Secret, Kubernetes Secret, Vault 같은 secret 저장소를
사용합니다.

## Basic auth의 한계

Basic auth는 자격 증명을 암호화하지 않습니다. 운영에서는 반드시 HTTPS 뒤에서
사용합니다. 인터넷에 직접 노출할 때는 SSO, OAuth2 proxy, ingress 인증 계층도
고려합니다.

Tempo `3200`, OTLP `4317`과 `4318`, Collector health `13133`, Alertmanager
`9093` 포트도 로컬 검증을 위해 공개되어 있습니다. 운영에서는 내부
네트워크로 제한하거나 인증 proxy와 TLS를 적용합니다.

## 확인 방법

무인증 요청은 `401 Unauthorized`여야 합니다.

```bash
curl -i http://localhost:3100/loki/api/v1/labels
```

인증 요청은 성공해야 합니다.

```bash
set -a && . ./.env && set +a
curl -u "$LOKI_BASIC_AUTH_USERNAME:$LOKI_BASIC_AUTH_PASSWORD" \
  http://localhost:3100/loki/api/v1/labels
```
