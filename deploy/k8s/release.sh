#!/usr/bin/env bash
# Renders deploy/k8s/.release/<overlay>/ (git-ignored): a kustomization that
# pins the container images and generates the Secrets, ready for
#
#   kubectl apply -k deploy/k8s/.release/<overlay>
#
# Usage: deploy/k8s/release.sh <local|production>
#
# Environment:
#   API_IMAGE, GAANAPY_IMAGE        image references: name:tag or name@sha256:...
#   RESONANCE_JWT_SECRET            32+ characters (local: generated once, then kept)
#   RESONANCE_DATABASE_URL          PostgreSQL URL (default with components/postgres:
#                                   the in-cluster database)
#   RESONANCE_POSTGRES_PASSWORD     for components/postgres (local: generated once)
#   RESONANCE_PLAYBACK_SIGNING_SECRET  optional, for PLAYBACK_MODE=secure_link
#   RESONANCE_CORS_ALLOWED_ORIGINS  optional, comma separated browser origins
#   RESONANCE_HOST                  public host name (overlays with an HTTPRoute)
#   RESONANCE_GATEWAY_NAME          parent Gateway (default: gateway)
#   RESONANCE_GATEWAY_NAMESPACE     its namespace (default: gateway-system)
#
# Secret values are written only to files under .release/ (mode 0600) and are
# never printed.
set -euo pipefail

die() {
    echo "release.sh: $*" >&2
    exit 1
}

overlay="${1:-}"
[[ "$overlay" =~ ^[a-z0-9-]+$ ]] || die "usage: release.sh <overlay>"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
overlay_dir="$here/overlays/$overlay"
[[ -f "$overlay_dir/kustomization.yaml" ]] || die "unknown overlay '$overlay'"

: "${API_IMAGE:?API_IMAGE is required}"
: "${GAANAPY_IMAGE:?GAANAPY_IMAGE is required}"

umask 077
out="$here/.release/$overlay"
mkdir -p "$out"

uses_postgres=false
grep -Eq '^[[:space:]]*-[[:space:]]*(\.\./)+components/postgres/?[[:space:]]*$' "$overlay_dir/kustomization.yaml" &&
    uses_postgres=true
has_route=false
grep -qs '^kind: HTTPRoute' "$overlay_dir"/*.yaml && has_route=true

random_hex() { od -An -N"$1" -tx1 /dev/urandom | tr -d ' \n'; }

# Value of KEY in an env file from a previous render, if any.
previous() { [[ -f "$1" ]] && sed -n "s/^$2=//p" "$1" | head -n 1 || true; }

single_line() { [[ "$2" != *$'\n'* && "$2" != *$'\r'* ]] || die "$1 must be a single line"; }

jwt="${RESONANCE_JWT_SECRET:-}"
pg_password="${RESONANCE_POSTGRES_PASSWORD:-}"
if [[ "$overlay" == local ]]; then
    # Local clusters keep their generated secrets across renders: the
    # database only reads POSTGRES_PASSWORD when it is first initialised.
    [[ -n "$jwt" ]] || jwt="$(previous "$out/secrets.env" JWT_SECRET)"
    [[ -n "$jwt" ]] || jwt="$(random_hex 32)"
    if $uses_postgres; then
        [[ -n "$pg_password" ]] || pg_password="$(previous "$out/postgres.env" POSTGRES_PASSWORD)"
        [[ -n "$pg_password" ]] || pg_password="$(random_hex 24)"
    fi
fi
[[ ${#jwt} -ge 32 ]] || die "RESONANCE_JWT_SECRET must be at least 32 characters"
single_line RESONANCE_JWT_SECRET "$jwt"

database_url="${RESONANCE_DATABASE_URL:-}"
if [[ -z "$database_url" ]]; then
    $uses_postgres || die "RESONANCE_DATABASE_URL is required for overlay '$overlay'"
    [[ -n "$pg_password" ]] || die "RESONANCE_POSTGRES_PASSWORD is required for overlay '$overlay'"
    [[ "$pg_password" =~ ^[A-Za-z0-9._~-]+$ ]] ||
        die "RESONANCE_POSTGRES_PASSWORD must be URL-safe ([A-Za-z0-9._~-]) to derive DATABASE_URL"
    database_url="postgres://resonance:${pg_password}@postgres:5432/resonance"
fi
[[ "$database_url" =~ ^postgres(ql)?:// ]] || die "RESONANCE_DATABASE_URL must be a postgres:// URL"
single_line RESONANCE_DATABASE_URL "$database_url"

{
    printf 'JWT_SECRET=%s\n' "$jwt"
    printf 'DATABASE_URL=%s\n' "$database_url"
    if [[ -n "${RESONANCE_PLAYBACK_SIGNING_SECRET:-}" ]]; then
        single_line RESONANCE_PLAYBACK_SIGNING_SECRET "$RESONANCE_PLAYBACK_SIGNING_SECRET"
        printf 'PLAYBACK_SIGNING_SECRET=%s\n' "$RESONANCE_PLAYBACK_SIGNING_SECRET"
    fi
} >"$out/secrets.env"
if $uses_postgres; then
    [[ -n "$pg_password" ]] || die "RESONANCE_POSTGRES_PASSWORD is required for overlay '$overlay'"
    single_line RESONANCE_POSTGRES_PASSWORD "$pg_password"
    printf 'POSTGRES_PASSWORD=%s\n' "$pg_password" >"$out/postgres.env"
else
    rm -f "$out/postgres.env"
fi

# kustomize `images` entry for a logical image name used in the manifests.
image_entry() {
    local name="$1" ref="$2" repo
    [[ "$ref" =~ ^[a-z0-9]([a-z0-9._/:-]*[a-z0-9])?(@sha256:[a-f0-9]{64})?$ ]] ||
        die "invalid image reference for $name: '$ref'"
    printf '  - name: %s\n' "$name"
    if [[ "$ref" == *@* ]]; then
        repo="${ref%@*}"
        # Drop a tag in front of the digest (name:tag@sha256:...).
        [[ "${repo##*/}" == *:* ]] && repo="${repo%:*}"
        printf '    newName: %s\n    digest: %s\n' "$repo" "${ref#*@}"
    elif [[ "${ref##*/}" == *:* ]]; then
        printf '    newName: %s\n    newTag: "%s"\n' "${ref%:*}" "${ref##*:}"
    else
        printf '    newName: %s\n' "$ref"
    fi
}

cors="${RESONANCE_CORS_ALLOWED_ORIGINS:-}"
[[ "$cors" =~ ^[A-Za-z0-9.:/,_-]*$ ]] || die "RESONANCE_CORS_ALLOWED_ORIGINS contains unexpected characters"

if $has_route; then
    host="${RESONANCE_HOST:-}"
    [[ -n "$host" ]] || die "RESONANCE_HOST is required for overlay '$overlay'"
    gateway="${RESONANCE_GATEWAY_NAME:-gateway}"
    gateway_ns="${RESONANCE_GATEWAY_NAMESPACE:-gateway-system}"
    dns='^[a-z0-9]([a-z0-9.-]{0,251}[a-z0-9])?$'
    [[ "$host" =~ $dns ]] || die "RESONANCE_HOST must be a lower-case DNS name"
    [[ "$gateway" =~ $dns && "$gateway_ns" =~ $dns ]] || die "invalid Gateway name or namespace"
fi

{
    echo "# Generated by deploy/k8s/release.sh for overlay '$overlay'. Do not commit."
    echo "apiVersion: kustomize.config.k8s.io/v1beta1"
    echo "kind: Kustomization"
    echo "namespace: resonance"
    echo "resources:"
    echo "  - ../../overlays/$overlay"
    echo "images:"
    image_entry resonance-api "$API_IMAGE"
    image_entry resonance-gaanapy "$GAANAPY_IMAGE"
    echo "secretGenerator:"
    echo "  - name: resonance-secrets"
    echo "    envs: [secrets.env]"
    if $uses_postgres; then
        echo "  - name: resonance-postgres"
        echo "    envs: [postgres.env]"
    fi
    if [[ -n "$cors" ]]; then
        echo "configMapGenerator:"
        echo "  - name: resonance-config"
        echo "    behavior: merge"
        echo "    literals:"
        echo "      - \"CORS_ALLOWED_ORIGINS=$cors\""
    fi
    if $has_route; then
        echo "patches:"
        echo "  - target:"
        echo "      group: gateway.networking.k8s.io"
        echo "      kind: HTTPRoute"
        echo "      name: api"
        echo "    patch: |-"
        echo "      - op: replace"
        echo "        path: /spec/hostnames"
        echo "        value: [\"$host\"]"
        echo "      - op: replace"
        echo "        path: /spec/parentRefs/0"
        echo "        value: {name: \"$gateway\", namespace: \"$gateway_ns\"}"
    fi
} >"$out/kustomization.yaml"

if command -v kubectl >/dev/null 2>&1; then
    kubectl kustomize "$out" >/dev/null || die "kustomize could not render $out"
fi

echo "Rendered overlay '$overlay' to ${out#"$PWD"/}"
echo "Apply with: kubectl apply -k ${out#"$PWD"/}"
