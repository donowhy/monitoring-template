#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ -f "$SCRIPT_DIR/../.env" ]; then
  set -a
  # shellcheck disable=SC1091
  . "$SCRIPT_DIR/../.env"
  set +a
fi

PROMETHEUS_URL="${PROMETHEUS_URL:-http://localhost:9090}"
LOKI_URL="${LOKI_URL:-http://localhost:3100}"
TEMPO_URL="${TEMPO_URL:-http://localhost:3200}"
ALERTMANAGER_URL="${ALERTMANAGER_URL:-http://localhost:9093}"
APP_URL="${APP_URL:-http://localhost:8080}"
: "${LOKI_BASIC_AUTH_USERNAME:?Set LOKI_BASIC_AUTH_USERNAME in .env}"
: "${LOKI_BASIC_AUTH_PASSWORD:?Set LOKI_BASIC_AUTH_PASSWORD in .env}"

printf 'Generating demo traffic...\n'
i=0
while [ "$i" -lt 10 ]; do
  curl --fail --silent "$APP_URL/api/hello" >/dev/null
  i=$((i + 1))
done
curl --silent "$APP_URL/api/fail" >/dev/null

printf 'Waiting for metrics, logs, traces, and alerts to be collected...\n'
sleep 12

printf '\nPrometheus target health:\n'
curl --fail --silent --get "$PROMETHEUS_URL/api/v1/query" \
  --data-urlencode 'query=up{job="demo-app"}'

printf '\n\nCustom application metric:\n'
curl --fail --silent --get "$PROMETHEUS_URL/api/v1/query" \
  --data-urlencode 'query=demo_hello_requests_total'

printf '\n\nRecent Loki logs:\n'
curl --fail --silent --user "$LOKI_BASIC_AUTH_USERNAME:$LOKI_BASIC_AUTH_PASSWORD" \
  --get "$LOKI_URL/loki/api/v1/query_range" \
  --data-urlencode 'query={service="demo-app"} |= "Handled hello request"' \
  --data-urlencode 'limit=5'

printf '\n\nRecent Tempo traces:\n'
TEMPO_RESPONSE=$(curl --fail --silent --get "$TEMPO_URL/api/search" \
  --data-urlencode 'q={ resource.service.name = "demo-app" }' \
  --data-urlencode 'limit=5')
printf '%s' "$TEMPO_RESPONSE"
printf '%s' "$TEMPO_RESPONSE" | grep --quiet '"traceID"'

printf '\n\nAlertmanager alerts:\n'
ALERTMANAGER_RESPONSE=$(curl --fail --silent "$ALERTMANAGER_URL/api/v2/alerts")
printf '%s' "$ALERTMANAGER_RESPONSE"
printf '%s' "$ALERTMANAGER_RESPONSE" | grep --quiet '"alertname":"DemoAppIntentionalError"'

printf '\n\nSmoke test completed.\n'
