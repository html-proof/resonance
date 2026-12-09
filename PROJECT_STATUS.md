# Project status

Last updated: 2026-12-10.

## Done

- **Backend (`backend/`)**: Rust API (Axum 0.8, SQLx/PostgreSQL, Redis or in-memory cache, GaanaPy client). It covers auth, music, playback, playlists, library, users and health. OpenAPI is served at `/api-docs/openapi.json` and Swagger UI at `/docs`.
  - `cargo build`, `cargo clippy --all-targets -D warnings` and `cargo fmt` are clean (run in Docker via `scripts/cargo-docker.*`).
  - `cargo test`: 90 unit tests and 35 integration tests pass against PostgreSQL 17, using a wiremock GaanaPy loaded with captured fixtures.
  - Provider image URLs are upgraded to HTTPS. Playback sessions report `up_next_total` next to the 20-song `up_next` preview.
  - Docker image `backend/Dockerfile` builds. A live smoke test (`register → search → song → album → artist → charts → playlists → favourites → playback → history → recommendations`) passed 33/33 against a real GaanaPy.
- **GaanaPy image** (`infrastructure/gaanapy/Dockerfile`): pinned to commit `64bf3be`, runs as non-root, includes a health check.
- **Docker Compose** (`docker-compose.yml`, `.env.example`, `infrastructure/nginx/`): PostgreSQL, Redis, GaanaPy, API and nginx. All are hardened (read-only root, no capabilities), and the databases sit on an internal-only network. nginx publishes only `/api/`, `/health` and `/docs` (Swagger UI, when `ENABLE_SWAGGER=true`), plus `secure_link` media when `PLAYBACK_MODE=secure_link`. Every other path, `/` included, answers 404. Verified locally: every service healthy, `deploy/smoke-test.sh` passes (health, register, `/auth/me`), other paths 404.
- **Kubernetes** (`deploy/k8s/`): Kustomize base with `local` (in-cluster PostgreSQL) and `production` (managed PostgreSQL, Gateway API HTTPRoute, HPA, PDBs, default-deny network policies) overlays. The namespace enforces pod-security `restricted`. `release.sh` pins images and generates Secrets into the git-ignored `.release/`.
  - Verified on k3s v1.36.7 in Docker: local overlay rollout with 0 restarts and the smoke test passing, also with the network policies added (pods other than the API are refused by Postgres, Redis and GaanaPy).
  - The production release passes a server-side dry run with Gateway API v1.7.0 CRDs. kubeconform validates every rendered overlay.
- **CI/CD** (`.github/workflows/delivery.yml`, on `instabox-medium` runners): build both images once, Trivy gate, actionlint plus kubeconform, Compose and kind smoke tests, the Backend workflow (now `workflow_call`), push the tested images to GHCR on `main` and `v*`, then deploy to the `production` environment when `KUBE_CONFIG` is set. Actions are pinned by SHA, and Dependabot is configured. actionlint and shellcheck are clean locally. The workflow itself has not run on GitHub yet. See `docs/deployment.md`.

## In progress / next

1. Android app (`android/`).
2. README, Makefile.
3. Trivy reports fixable HIGH (not CRITICAL) findings: Debian packages in both base images (CI now pulls fresh bases) and `msgpack` 1.1.2 in GaanaPy's pinned requirements.

## Removed

- The Next.js web app (`web/`) was removed on request on 2026-12-10. The API keeps browser sign-in support (`platform: "web"`: HttpOnly refresh cookie, double-submit CSRF header, CORS limited to `CORS_ALLOWED_ORIGINS`) for any future browser client.

## Findings to keep

- GaanaPy `stream_urls` are produced by decrypting Gaana's protected links. Resonance discards them at deserialisation and only issues signed URLs for an operator-licensed media origin (`PLAYBACK_MODE=secure_link`). The default is `disabled`.
- Gaana's CDN (Akamai) intermittently answers **403 Access Denied** to GaanaPy. This was observed for `/trending`, `/newreleases` and `/artists/tracks/` after bursts of requests, first from the container and then from the host. GaanaPy reports these as `404 Unable to find any results!`, so Resonance shows empty sections. Resonance does not try to evade the block. Caching keeps request volume low.
- GaanaPy `/playlists/info/` returns 404 (`detail: "SUCCESS"`) for chart playlists, so chart track lists are unavailable upstream.
- Some Gaana seokeys contain capitals that GaanaPy's own validator rejects. Gaana resolves them case-insensitively, so Resonance lower-cases every provider seokey.
