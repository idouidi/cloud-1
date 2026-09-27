FROM alpine:3.23

RUN apk add --no-cache nginx curl openssl ca-certificates \
    && mkdir -p /etc/nginx/ssl /var/run/nginx

COPY ./nginx.conf /etc/nginx/nginx.conf
COPY ./entrypoint.sh /usr/local/bin/nginx-entrypoint.sh

RUN chmod +x /usr/local/bin/nginx-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/nginx-entrypoint.sh"]
