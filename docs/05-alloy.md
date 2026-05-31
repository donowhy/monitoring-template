# Alloy 운영 기초

## 역할

Grafana Alloy는 telemetry 데이터를 수집하고 전달하는 에이전트입니다. 이
예제에서는 Docker socket을 읽어 `demo-app` 컨테이너 로그만 Loki로 보냅니다.

```alloy
rule {
  source_labels = ["__meta_docker_container_label_com_docker_compose_service"]
  regex         = "demo-app"
  action        = "keep"
}
```

수집 대상을 제한하지 않으면 호스트의 모든 Docker 로그를 읽을 수 있습니다.
운영에서는 필요한 서비스만 명시적으로 선택하세요.

## 로그 전달 경로

```text
Docker stdout/stderr
  -> discovery.docker
  -> discovery.relabel
  -> loki.source.docker
  -> loki.write
  -> Loki
```

Loki 주소는 환경변수로 설정합니다.

```dotenv
ALLOY_LOKI_URL=http://loki-gateway:8080/loki/api/v1/push
LOKI_BASIC_AUTH_USERNAME=replace-me
LOKI_BASIC_AUTH_PASSWORD=replace-with-a-strong-password
```

## Docker socket 주의 사항

`/var/run/docker.sock` 접근 권한은 강력합니다. Docker socket에 접근할 수 있는
프로세스는 호스트의 컨테이너 정보를 읽을 수 있습니다.

- Alloy 컨테이너에 불필요한 권한을 추가하지 않습니다.
- socket은 이 예제처럼 read-only로 mount합니다.
- Kubernetes에서는 Docker socket 대신 Kubernetes discovery를 사용합니다.

## 장애 확인

Alloy UI:

```text
http://localhost:12345
```

로그:

```bash
docker compose logs --tail=100 alloy
```

확인 순서:

1. `loki.source.docker`가 대상 컨테이너를 발견했는지 확인합니다.
2. `loki.write`에 전송 오류가 있는지 확인합니다.
3. `ALLOY_LOKI_URL`이 Alloy 컨테이너에서 접근 가능한 주소인지 확인합니다.
