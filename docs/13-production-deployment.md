# 운영 배포 전환

## 이 Compose 구성의 목적

현재 구성은 로컬 학습과 기능 검증용입니다. 운영에서는 그대로 노출하지 말고
가용성, 보안, 저장소, 배포 자동화를 추가해야 합니다.

## 운영 전환 체크리스트

- Grafana와 Loki gateway 앞에 HTTPS 적용
- Prometheus 외부 노출 제한
- Loki object storage와 retention 설정
- Tempo object storage, retention, sampling 설정
- Alertmanager 고가용성, receiver, silence 정책 설정
- Grafana 외부 DB 또는 백업 구성
- secret manager 사용
- 리소스 요청량과 제한 설정
- 알림 규칙과 수신 채널 구성
- 버전 업그레이드와 rollback 절차 작성

## Kubernetes로 이동할 때

Docker socket 기반 discovery를 그대로 사용하지 않습니다.

- Alloy 또는 OTEL Collector는 Kubernetes discovery와 RBAC를 사용합니다.
- Grafana, Loki, Prometheus는 Helm chart 또는 GitOps로 배포합니다.
- Ingress, NetworkPolicy, Secret, PVC 또는 object storage를 설계합니다.
- 단일 인스턴스에서 고가용성 구성으로 변경할지 결정합니다.
