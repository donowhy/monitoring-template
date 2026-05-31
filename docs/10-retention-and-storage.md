# 보존 기간과 저장소

## 먼저 결정할 항목

- 메트릭과 로그를 며칠 보관할지 결정합니다.
- 일별 증가량과 최대 디스크 사용량을 측정합니다.
- 디스크 부족 시 삭제, 증설, 장기 저장소 이전 정책을 정합니다.

## Prometheus

현재 예제는 로컬 Docker volume과 Prometheus 기본 보존 기간을 사용합니다.
운영에서는 `--storage.tsdb.retention.time`과 디스크 알림을 명시적으로
설정하세요. 장기 보관이 필요하면 Thanos, Mimir 같은 외부 저장 계층을
검토합니다.

## Loki

현재 Loki는 학습용 파일시스템 저장소를 사용합니다. 단일 호스트가 손상되면
로그도 함께 사라질 수 있습니다.

운영에서는 다음 항목을 설계합니다.

- S3 호환 object storage
- retention 기간
- compactor 설정
- object storage lifecycle
- 로그 유입량과 label cardinality

## Tempo

현재 Tempo도 학습용 로컬 volume에 trace를 저장하고 1시간 보존합니다. 운영
환경에서는 object storage, trace 보존 기간, sampling 정책을 함께 설계합니다.

## 용량 관찰

```bash
docker system df
docker volume ls
docker compose exec prometheus df -h /prometheus
docker compose exec loki df -h /loki
docker compose exec tempo df -h /var/tempo
```
