# Project status

Last updated: 2026-12-10.

## Done

- **Backend (`backend/`)**: Rust API (Axum 0.8, SQLx/PostgreSQL, Redis or in-memory cache, GaanaPy client). It covers auth, music, playback, playlists, library, users and health. OpenAPI is served at `/api-docs/openapi.json` and Swagger UI at `/docs`.
  - `cargo build`, `cargo clippy --all-targets -D warnings` and `cargo fmt` are clean (run in Docker via `scripts/cargo-docker.*`).
  - `cargo test`: 90 unit tests and 35 integration tests pass against PostgreSQL 17, using a wiremock GaanaPy loaded with captured fixtures.
  - Provider image URLs are upgraded to HTTPS. Playback sessions report `up_next_total` next to the 20-song `up_next` preview.
  - Docker image `backend/Dockerfile` builds. A live smoke test (`register → search → song → album → artist → charts → playlists → favourites → playback → history → recommendations`) passed 33/33 against a real GaanaPy.
- **GaanaPy image** (`infrastructure/gaanapy/Dockerfile`): pinned to commit `64bf3be`, runs as non-root, includes a health check.

## In progress / next

1. Android app (`android/`).
2. `docker-compose.yml`, nginx (`secure_link` media location), CI workflows, docs, README, Makefile.

## Removed

- The Next.js web app (`web/`) was removed on request on 2026-12-10. The API keeps browser sign-in support (`platform: "web"`: HttpOnly refresh cookie, double-submit CSRF header, CORS limited to `CORS_ALLOWED_ORIGINS`) for any future browser client.

## Findings to keep

- GaanaPy `stream_urls` are produced by decrypting Gaana's protected links. Resonance discards them at deserialisation and only issues signed URLs for an operator-licensed media origin (`PLAYBACK_MODE=secure_link`). The default is `disabled`.
- Gaana's CDN (Akamai) intermittently answers **403 Access Denied** to GaanaPy. This was observed for `/trending`, `/newreleases` and `/artists/tracks/` after bursts of requests, first from the container and then from the host. GaanaPy reports these as `404 Unable to find any results!`, so Resonance shows empty sections. Resonance does not try to evade the block. Caching keeps request volume low.
- GaanaPy `/playlists/info/` returns 404 (`detail: "SUCCESS"`) for chart playlists, so chart track lists are unavailable upstream.
- Some Gaana seokeys contain capitals that GaanaPy's own validator rejects. Gaana resolves them case-insensitively, so Resonance lower-cases every provider seokey.
