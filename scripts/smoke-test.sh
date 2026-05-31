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

printf 'Waiting for metrics and logs to be collected...\n'
sleep 8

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

printf '\n\nSmoke test completed.\n'
