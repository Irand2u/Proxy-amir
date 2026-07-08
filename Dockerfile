##############################################################
#  MTProxyMax on Railway — Personal Proxy
#  Engine: telemt 3.4.11 (official image)
#  Compatible with Railway free/hobby plan
##############################################################

FROM ghcr.io/samnet-dev/mtproxymax-telemt:3.4.11-3bd5637

# ── Default environment (override in Railway Variables) ───
ENV PROXY_PORT=8443 \
    MAX_CONNECTIONS=256 \
    LOG_LEVEL=info \
    FAKE_TLS_DOMAIN=www.google.com

# ── Copy entrypoint ────────────────────────────────────────
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 8443

ENTRYPOINT ["/entrypoint.sh"]
