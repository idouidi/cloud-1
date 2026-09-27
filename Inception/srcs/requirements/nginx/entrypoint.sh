#!/bin/sh
set -eu

cert=/etc/nginx/ssl/inception.crt
key=/etc/nginx/ssl/inception.key

public_port="${HTTPS_PORT:-443}"
case "$public_port" in
  ''|*[!0-9]*) echo 'HTTPS_PORT must be a number.' >&2; exit 1 ;;
esac
if [ "$public_port" -lt 1 ] || [ "$public_port" -gt 65535 ]; then
  echo 'HTTPS_PORT must be between 1 and 65535.' >&2
  exit 1
fi

if [ "$public_port" = 443 ]; then
  port_suffix=''
else
  port_suffix=":$public_port"
fi
sed -i "s/__PUBLIC_PORT_SUFFIX__/$port_suffix/g" /etc/nginx/nginx.conf

if [ ! -s "$cert" ] || [ ! -s "$key" ]; then
  domain="${DOMAIN_NAME:-localhost}"
  host="${domain%%:*}"
  case "$host" in
    *[!0-9.]* ) san="DNS:$host" ;;
    * ) san="IP:$host" ;;
  esac
  openssl req -x509 -newkey rsa:2048 -sha256 -nodes -days 365 \
    -keyout "$key" -out "$cert" \
    -subj "/CN=$host" -addext "subjectAltName=$san"
  chmod 600 "$key"
fi

exec nginx -g 'daemon off;'
