#!/usr/bin/env bash
# End-to-end check of a running Resonance deployment through its entry point
# (nginx, a port-forward, or the public URL):
#   1. /api/v1/health answers with the database and cache up. The catalogue
#      provider may be degraded: the check never depends on Gaana.
#   2. Sign-in is Google-only and enforced: /auth/google is configured and
#      rejects a forged token, password registration is gone, and private
#      endpoints refuse anonymous callers. The onboarding catalogue is public.
#
# A real sign-in needs a Google account, so no account is created here; the
# Flutter contract test (flutter_app/test/live) covers that with a real token.
#
# Usage: deploy/smoke-test.sh BASE_URL [--health-only]
# (--skip-register is accepted as an alias of --health-only.)
# Needs curl, python3 and openssl.
set -euo pipefail

base="${1:?usage: smoke-test.sh BASE_URL [--health-only]}"
base="${base%/}"
auth_checks=true
[[ "${2:-}" == "--health-only" || "${2:-}" == "--skip-register" ]] && auth_checks=false

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
umask 077

ready=""
for _ in $(seq 1 45); do
    if ready="$(curl -fsS --max-time 5 "$base/api/v1/health" 2>/dev/null)"; then
        break
    fi
    ready=""
    sleep 2
done
[[ -n "$ready" ]] || {
    echo "smoke-test: $base/api/v1/health did not answer within 90 s" >&2
    exit 1
}

python3 - "$ready" <<'EOF'
import json
import sys

r = json.loads(sys.argv[1])
print(
    f"health: status={r['status']} version={r['version']} "
    f"database={r['database']['status']} cache={r['cache']['status']}({r['cache']['backend']}) "
    f"provider={r['provider']['status']} playback={r['playback_mode']}"
)
assert r["database"]["status"] == "up", "database is not up"
assert r["cache"]["status"] == "up", "cache is not up"
EOF

$auth_checks || exit 0

# status METHOD PATH [JSON]: prints the HTTP status, keeps the body in $work/body.
status() {
    local args=(-sS --max-time 15 -o "$work/body" -w '%{http_code}' -X "$1" "$base$2")
    [[ $# -ge 3 ]] && args+=(-H 'Content-Type: application/json' --data-binary "$3")
    curl "${args[@]}"
}
fail() {
    echo "smoke-test: $1" >&2
    python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("error"))' "$work/body" >&2 2>/dev/null || true
    exit 1
}

# A well-formed token signed by nobody: header.payload.signature, all base64url.
b64() { openssl base64 -A | tr '+/' '-_' | tr -d '='; }
header="$(printf '{"alg":"RS256","kid":"smoke-test","typ":"JWT"}' | b64)"
payload="$(printf '{"sub":"smoke-test","aud":"smoke-test"}' | b64)"
signature="$(head -c 64 /dev/urandom | b64)"
forged="$header.$payload.$signature"

code="$(status POST /api/v1/auth/google "{\"id_token\":\"$forged\",\"platform\":\"android\"}")"
case "$code" in
    401) echo "auth: /auth/google rejects a forged Google token" ;;
    503) fail "/auth/google answered 503: set FIREBASE_PROJECT_ID, and let the API reach www.googleapis.com" ;;
    *) fail "/auth/google answered HTTP $code to a forged token (expected 401)" ;;
esac

code="$(status POST /api/v1/auth/register '{"email":"smoke@example.com","username":"smoke","password":"not-used-anywhere"}')"
[[ "$code" == 404 || "$code" == 405 ]] || fail "/auth/register answered HTTP $code; password sign-up must not exist"
echo "auth: password registration is not offered"

code="$(status GET /api/v1/users/me/preferences)"
[[ "$code" == 401 ]] || fail "/users/me/preferences answered HTTP $code without a session (expected 401)"
echo "auth: private endpoints refuse anonymous callers"

code="$(status GET /api/v1/onboarding/languages)"
[[ "$code" == 200 ]] || fail "/onboarding/languages answered HTTP $code"
python3 - "$work/body" <<'EOF2'
import json
import sys

languages = json.load(open(sys.argv[1]))["data"]
assert languages, "no onboarding languages"
print(f"onboarding: {len(languages)} languages offered")
EOF2
echo "smoke-test: OK"
