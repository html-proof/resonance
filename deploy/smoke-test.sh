#!/usr/bin/env bash
# End-to-end check of a running Resonance deployment through its entry point
# (nginx, a port-forward, or the public URL):
#   1. /api/v1/health answers with the database and cache up. The catalogue
#      provider may be degraded: the check never depends on Gaana.
#   2. A throwaway account can register, and /auth/me returns it.
#
# Usage: deploy/smoke-test.sh BASE_URL [--skip-register]
# Needs curl and python3. Credentials are generated per run, sent on stdin or
# from a 0600 file, and never printed.
set -euo pipefail

base="${1:?usage: smoke-test.sh BASE_URL [--skip-register]}"
base="${base%/}"
register=true
[[ "${2:-}" == "--skip-register" ]] && register=false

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

$register || exit 0

suffix="$(od -An -N5 -tx1 /dev/urandom | tr -d ' \n')"
password="$(od -An -N18 -tx1 /dev/urandom | tr -d ' \n')"
username="smoke_$suffix"
printf '{"email":"%s@example.com","username":"%s","password":"%s","device_name":"smoke test"}' \
    "$username" "$username" "$password" >"$work/register.json"

status="$(curl -sS --max-time 15 -o "$work/registered.json" -w '%{http_code}' \
    -X POST "$base/api/v1/auth/register" \
    -H 'Content-Type: application/json' --data-binary "@$work/register.json")"
[[ "$status" == 201 ]] || {
    echo "smoke-test: register answered HTTP $status" >&2
    python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("error"))' "$work/registered.json" >&2 || true
    exit 1
}

python3 - "$work/registered.json" "$work/auth.header" <<'EOF'
import json
import sys

data = json.load(open(sys.argv[1]))["data"]
with open(sys.argv[2], "w") as f:
    f.write(f"Authorization: Bearer {data['access_token']}\n")
EOF

curl -fsS --max-time 10 -H "@$work/auth.header" "$base/api/v1/auth/me" >"$work/me.json"
python3 - "$work/me.json" "$username" <<'EOF'
import json
import sys

me = json.load(open(sys.argv[1]))["data"]
assert me["username"] == sys.argv[2], f"unexpected user {me['username']!r}"
print(f"auth: registered and read back {me['username']}")
EOF
echo "smoke-test: OK"
