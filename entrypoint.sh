#!/bin/sh
set -e

echo "MTProxyMax — Railway Personal Proxy"

if [ -z "$PROXY_SECRET" ]; then
  echo "ERROR: PROXY_SECRET is not set!"
  exit 1
fi

SECRET=$(echo "$PROXY_SECRET" | tr -d ' ')
PORT="${PROXY_PORT:-8443}"

if echo "$SECRET" | grep -qi "^dd"; then
  echo "FakeTLS mode: ON"
  DOMAIN="${FAKE_TLS_DOMAIN:-www.google.com}"
  exec telemt --port "$PORT" --secret "$SECRET" --max-connections "${MAX_CONNECTIONS:-256}" --domain "$DOMAIN"
else
  echo "FakeTLS mode: OFF"
  exec telemt --port "$PORT" --secret "$SECRET" --max-connections "${MAX_CONNECTIONS:-256}"
fi