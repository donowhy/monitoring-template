# 백업과 복구

## 무엇을 백업할지 구분

| 대상 | 저장 위치 | 권장 방식 |
| --- | --- | --- |
| Compose와 설정 | Git 저장소 | Git 원격 저장소 |
| Grafana dashboard | `grafana/` | provisioning 파일을 Git 관리 |
| Grafana 로컬 DB | `grafana-data` volume | 정기 백업 또는 외부 DB |
| Prometheus TSDB | `prometheus-data` volume | snapshot 또는 장기 저장 계층 |
| Loki 로그 | `loki-data` volume | 운영에서는 object storage |
| Tempo trace | `tempo-data` volume | 운영에서는 object storage |
| Alertmanager silence | `alertmanager-data` volume | 정기 백업 또는 선언형 관리 |

## 복구 우선순위

1. Git에서 Compose와 provisioning 파일을 복구합니다.
2. secret 저장소에서 `.env`에 해당하는 값을 복구합니다.
3. 데이터 volume 또는 외부 저장소 연결을 복구합니다.
4. `docker compose up -d` 후 스모크 테스트를 실행합니다.

## 주의 사항

```bash
docker compose down -v
```

위 명령은 로컬 volume 데이터를 삭제합니다. 운영 데이터가 있는 환경에서
실행하지 마세요. 복구 절차는 정기적으로 별도 환경에서 연습합니다.
