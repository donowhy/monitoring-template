FROM nginx:1.29-alpine

RUN apk add --no-cache apache2-utils

COPY nginx.conf /etc/nginx/nginx.conf
COPY start-loki-gateway.sh /usr/local/bin/start-loki-gateway.sh

ENTRYPOINT ["/usr/local/bin/start-loki-gateway.sh"]

