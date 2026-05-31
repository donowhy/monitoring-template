#!/usr/bin/env sh
set -eu

: "${LOKI_BASIC_AUTH_USERNAME:?Set LOKI_BASIC_AUTH_USERNAME}"
: "${LOKI_BASIC_AUTH_PASSWORD:?Set LOKI_BASIC_AUTH_PASSWORD}"

htpasswd -bcB /etc/nginx/.htpasswd \
  "$LOKI_BASIC_AUTH_USERNAME" \
  "$LOKI_BASIC_AUTH_PASSWORD"

exec nginx -g "daemon off;"
