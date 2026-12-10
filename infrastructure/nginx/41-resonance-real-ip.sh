#!/bin/sh
# Writes the real-IP settings included by default.conf.
#
# Behind a TLS terminator or another proxy, nginx sees the proxy as the
# client, so every visitor would share the API's per-IP rate limits.
# TRUSTED_PROXIES lists the addresses that proxy connects from (IPs or CIDR
# ranges, separated by commas or spaces). nginx then takes the client from
# the right-most X-Forwarded-For entry that is not one of them, and passes it
# to the API as X-Real-IP. Empty (the default) trusts no proxy: the
# connecting address is the client.
#
# Every listed proxy must append the client address to X-Forwarded-For (or
# replace the header): a listed address can claim to be any client.
set -eu
# An entry such as * must not expand to file names.
set -f

out=/tmp/resonance-real-ip.conf
: > "$out"

count=0
for proxy in $(printf '%s' "${TRUSTED_PROXIES:-}" | tr ',' ' '); do
    case "$proxy" in
        *[!0-9A-Fa-f.:/]*)
            echo "41-resonance-real-ip: TRUSTED_PROXIES entry '$proxy' is not an IP address or CIDR range" >&2
            exit 1
            ;;
    esac
    printf 'set_real_ip_from %s;\n' "$proxy" >> "$out"
    count=$((count + 1))
done

if [ "$count" -gt 0 ]; then
    printf 'real_ip_header X-Forwarded-For;\nreal_ip_recursive on;\n' >> "$out"
    echo "41-resonance-real-ip: client address from X-Forwarded-For behind $count trusted proxy range(s)"
else
    echo "41-resonance-real-ip: TRUSTED_PROXIES is empty, the connecting address is the client"
fi
