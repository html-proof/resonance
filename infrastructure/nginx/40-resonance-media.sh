#!/bin/sh
# Writes the /media/ locations included by default.conf.
#
# With PLAYBACK_MODE=secure_link, files under /srv/media/<seokey>/ are served
# only through URLs signed by the API:
#   /media/<token>/<expires>/<seokey>/<file>
#   token = base64url(md5("<expires>/<seokey> <secret>"))
# Invalid tokens get 403 and expired ones 410 (clients refresh on both).
# In every other mode /media/ answers 404, so nothing is ever served unsigned.
set -eu

out=/tmp/resonance-media.locations
mode="${PLAYBACK_MODE:-disabled}"
secret="${PLAYBACK_SIGNING_SECRET:-}"

if [ "$mode" = "secure_link" ]; then
    if [ "${#secret}" -lt 16 ]; then
        echo "40-resonance-media: PLAYBACK_SIGNING_SECRET must be at least 16 characters" >&2
        exit 1
    fi
    case "$secret" in
        *[!A-Za-z0-9_+/=.-]*)
            echo "40-resonance-media: PLAYBACK_SIGNING_SECRET may only contain A-Z a-z 0-9 _ + / = . -" >&2
            exit 1
            ;;
    esac
    cat > "$out" <<NGINX
location ~ "^/media/(?<token>[A-Za-z0-9_-]{22})/(?<expires>[0-9]{1,12})/(?<track>[a-z0-9_-]{1,200})/(?<file>[A-Za-z0-9_.-]{1,200})\$" {
    secure_link \$token,\$expires;
    secure_link_md5 "\$expires/\$track $secret";
    if (\$secure_link = "") { return 403; }
    if (\$secure_link = "0") { return 410; }
    alias /srv/media/\$track/\$file;
    types {
        application/vnd.apple.mpegurl m3u8;
        video/mp2t ts;
        audio/aac aac;
        audio/mp4 m4a mp4;
        audio/mpeg mp3;
    }
    add_header Cache-Control "private, no-store" always;
    add_header Access-Control-Allow-Origin "*" always;
}
location /media/ {
    return 404;
}
NGINX
    echo "40-resonance-media: serving signed media from /srv/media"
else
    printf 'location /media/ {\n    return 404;\n}\n' > "$out"
    echo "40-resonance-media: PLAYBACK_MODE=$mode, /media/ disabled"
fi
