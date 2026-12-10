# Reverse proxy in front of the Resonance API for Docker Compose deployments.
# Optionally serves operator-licensed media behind nginx `secure_link`
# (PLAYBACK_MODE=secure_link); otherwise /media/ always answers 404. Behind a
# proxy listed in TRUSTED_PROXIES, it passes on the client's address instead.
FROM nginxinc/nginx-unprivileged:stable-alpine
COPY --chmod=0644 default.conf /etc/nginx/conf.d/default.conf
COPY --chmod=0755 40-resonance-media.sh /docker-entrypoint.d/40-resonance-media.sh
COPY --chmod=0755 41-resonance-real-ip.sh /docker-entrypoint.d/41-resonance-real-ip.sh
EXPOSE 8080
HEALTHCHECK --interval=15s --timeout=3s --start-period=10s --retries=3 \
    CMD wget -q -O /dev/null http://127.0.0.1:8080/nginx-health || exit 1
