#!/bin/sh
set -e

##############################################################
#  entrypoint.sh — MTProxyMax Railway Launcher
##############################################################

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  MTProxyMax — Railway Personal Proxy"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# ── Validate PROXY_SECRET ──────────────────────────────────
if [ -z "$PROXY_SECRET" ]; then
  echo "❌ ERROR: PROXY_SECRET is not set!"
  echo "   Go to Railway → Variables → Add PROXY_SECRET"
  echo "   Value must be 32 hex characters."
  echo "   Example: ee$(openssl rand -hex 15 2>/dev/null || echo '0102030405060708090a0b0c0d0e0f')"
  exit 1
fi

# Strip spaces just in case
SECRET=$(echo "$PROXY_SECRET" | tr -d ' ')

# Validate hex format (32 chars)
if ! echo "$SECRET" | grep -qE '^[0-9a-fA-F]{32}$'; then
  echo "⚠️  WARNING: PROXY_SECRET should be exactly 32 hex characters."
  echo "   Current value length: $(echo -n "$SECRET" | wc -c)"
  echo "   Continuing anyway..."
fi

# ── Port ──────────────────────────────────────────────────
PORT="${PROXY_PORT:-8443}"

# ── FakeTLS prefix (dd prefix = FakeTLS mode) ────────────
if echo "$SECRET" | grep -qi "^dd"; then
  echo "✅ FakeTLS mode detected (secret starts with 'dd')"
  echo "   Masking as: ${FAKE_TLS_DOMAIN:-www.google.com}"
else
  echo "ℹ️  Standard mode (no FakeTLS)"
  echo "   Tip: For FakeTLS, prefix secret with 'dd'"
fi

echo ""
echo "📡 Starting proxy on port: $PORT"
echo "🔑 Secret: ${SECRET:0:8}************************"
echo "🔗 Proxy link will be:"
echo "   tg://proxy?server=YOUR_RAILWAY_HOST&port=YOUR_TCP_PORT&secret=$SECRET"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# ── Launch telemt ─────────────────────────────────────────
exec telemt \
  --port "$PORT" \
  --secret "$SECRET" \
  --max-connections "${MAX_CONNECTIONS:-256}" \
  ${FAKE_TLS_DOMAIN:+--domain "$FAKE_TLS_DOMAIN"} \
  2>&1
