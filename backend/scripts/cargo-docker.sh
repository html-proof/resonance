#!/usr/bin/env sh
# Runs cargo inside the official Rust Linux image (see cargo-docker.ps1).
set -eu
BACKEND_DIR="$(cd "$(dirname "$0")/.." && pwd)"
NETWORK="${RESONANCE_DOCKER_NETWORK:-bridge}"
exec docker run --rm \
  --network "$NETWORK" \
  -v "$BACKEND_DIR:/app" \
  -v resonance-cargo-registry:/usr/local/cargo/registry \
  -v resonance-cargo-target:/target \
  -e CARGO_TARGET_DIR=/target \
  -e CARGO_TERM_COLOR=never \
  ${DATABASE_URL:+-e DATABASE_URL="$DATABASE_URL"} \
  ${RUST_LOG:+-e RUST_LOG="$RUST_LOG"} \
  -w /app \
  rust:1-bookworm \
  sh -c "rustup component add clippy rustfmt >/dev/null 2>&1; cargo $*"
