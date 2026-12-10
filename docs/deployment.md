# Deployment

Resonance ships as two images, `resonance-api` (`backend/Dockerfile`) and
`resonance-gaanapy` (`infrastructure/gaanapy/Dockerfile`). They run in one of
two ways:

- **Docker Compose** (`docker-compose.yml`): PostgreSQL, Redis, GaanaPy, the API
  and nginx on one host.
- **Kubernetes** (`deploy/k8s/`): Kustomize manifests with a `local` overlay
  (in-cluster PostgreSQL, for kind or k3s) and a `production` overlay (managed
  PostgreSQL, Gateway API, autoscaling, network policies).

Both run with read-only root filesystems, as non-root users, with every Linux
capability dropped. GaanaPy is reachable only by the API, and no provider
credential or provider stream URL reaches a client. Playback stays `disabled`
unless an operator configures a licensed media origin (`PLAYBACK_MODE=secure_link`).

## Docker Compose

```sh
cp .env.example .env
# Fill in POSTGRES_PASSWORD and JWT_SECRET (openssl rand -hex 24 / -hex 32).
# FIREBASE_PROJECT_ID is preset to music-app-a7a1c.
docker compose up -d --build --wait
curl http://127.0.0.1:8080/api/v1/health
bash deploy/smoke-test.sh http://127.0.0.1:8080
```

nginx is the only published port (`HTTP_BIND:HTTP_PORT`, default
`127.0.0.1:8080`). It forwards `/api/`, `/health` and, when
`ENABLE_SWAGGER=true`, `/docs`. `/` shows a short page linking to the health
check and the docs; everything else answers 404. Put a TLS
terminator in front of it for anything public: `COOKIE_SECURE=true` is
required in production.

The databases sit on an `internal` network with no outbound access. GaanaPy
(for the provider), the API (for Google's token-signing keys, below) and nginx
(for its published port) also join `egress`.

### Behind a proxy

nginx passes the connecting address to the API as the client, and the API's
rate limits (`RATE_LIMIT_*`) count per client address. Behind a TLS
terminator, load balancer or tunnel, every request comes from that proxy, so
all clients would share one limit. Set `TRUSTED_PROXIES` to the addresses
the proxy connects from (IPs or CIDR ranges, comma separated). nginx then
takes the client from the right-most `X-Forwarded-For` entry that is not a
trusted proxy, and passes that on.

- The proxy must append the client's address to `X-Forwarded-For`, or replace
  the header. Any address listed can claim to be any client, so list only
  your proxies.
- A proxy on another machine connects from its own address.
- A proxy on the same host (connecting to `127.0.0.1:8080`) reaches nginx
  through the gateway of the Compose project's `egress` network, not
  `127.0.0.1`:
  `docker network inspect resonance_egress --format '{{(index .IPAM.Config 0).Gateway}}'`
  (the prefix is the Compose project name). The gateway can change when
  `docker compose down` recreates the network; `172.16.0.0/12` covers the
  ranges Docker assigns first, if nothing else on the host's network uses
  them.

To check it, look at nginx's access log (`docker compose logs nginx`): its
first field is the address the API sees.

### Google sign-in

Sign-in is Google-only, through Firebase Authentication. Clients send the
Firebase ID token to `POST /api/v1/auth/google`. The API checks its signature
against Google's public keys (fetched from `www.googleapis.com` and cached),
its issuer and audience (`FIREBASE_PROJECT_ID`), expiry and `auth_time`, and
that the provider is `google.com`. It then issues its own session. Accounts are
keyed on the Firebase UID, never on email or display name. No Firebase
service-account key is needed or used.

- Set `FIREBASE_PROJECT_ID` (Compose `.env`, `deploy/k8s/base/config.env`).
  Production refuses to start without it; elsewhere `/auth/google` answers 503.
- The API must reach `https://www.googleapis.com` over outbound HTTPS.
- `DELETE /api/v1/users/me` erases the account and everything tied to it. It
  needs a Google sign-in for the same UID at most
  `ACCOUNT_DELETION_MAX_AUTH_AGE_SECS` (default 600) seconds old.
- The project's Firestore and Storage are unused; deploy the deny-all rules
  once: `cd firebase && firebase deploy --only firestore:rules,storage`.
- `deploy/smoke-test.sh` checks that `/auth/google` is configured and rejects
  a forged token, that password sign-up is gone, and that private endpoints
  refuse anonymous callers. It creates no account.

### Recommendations

The personalised home (`GET /api/v1/recommendations/home`) is built per
listener and cached for `RECS_HOME_TTL_SECS`. Plays, skips, likes, follows,
playlist adds, searches and "not interested" are queued and applied in the
background by `RECS_SIGNAL_WORKERS` workers to a decayed taste profile; the
cached home is rebuilt only when that profile changes enough, never on every
play. An hourly job (`RECS_CF_INTERVAL_SECS`, one replica at a time) computes
"listeners who play X also play Y" from song pairs shared by at least
`RECS_CF_MIN_LISTENERS` listeners; it stores no user ids. Listening history
older than `LISTENING_HISTORY_RETENTION_DAYS` is deleted.

### Licensed media (optional)

With `PLAYBACK_MODE=secure_link`, `PLAYBACK_SIGNING_SECRET` set (16+
characters) and `PLAYBACK_MEDIA_BASE_URL=https://<host>/media`, nginx serves
`MEDIA_DIR/<seokey>/<file>` (mounted read-only) to holders of a valid,
unexpired link that the API signed. Only put media there that you are licensed
to distribute. Every other mode answers 404 under `/media/`.

### Catalogue sync

Languages, artists, genres and trending lists served under
`/api/v1/discovery/*` come from the server's own catalogue (`catalog_*`
tables), which a background job in the API fills from the catalogue provider.
The first run starts 15 seconds after boot, and later runs follow every 6 hours
(`CATALOG_*` settings in `backend/.env.example`). With several replicas, only
one syncs at a time. To fill a fresh database right away:

```sh
docker compose exec api resonance-api catalog-sync
```

`catalog_sync_runs` records each run's status, counts and errors. Operators
manage what clients see with plain SQL; no app release is needed:

- **Add a language:**
  `INSERT INTO catalog_languages (id, name, provider_name, source) VALUES ('tulu', 'Tulu', 'Tulu', 'manual');`
  It is synced on the next run and listed once it has tracks.
- **Hide a language:** set `is_active = false`.
- **Order languages:** lower `sort_order` values are listed first.
- **Native name and artwork:** set `native_name` and `image_url`.

The job paces its requests (`CATALOG_SYNC_REQUEST_DELAY_MS`, 2 s by default)
and only uses the provider's regular endpoints. It stops a run as soon as the
provider reports itself unavailable. GaanaPy answers "not found" when the
provider refuses its requests, so the job also stops after
`CATALOG_SYNC_MAX_MISSES_IN_A_ROW` such answers in a row. A stopped run hides
nothing, and `catalog_sync_runs` records it as `partial` or `failed`. Confirm that your catalogue provider's terms
permit this use before you enable it in production.

## Kubernetes

```
deploy/k8s/
  base/                  namespace (pod-security: restricted), api, gaanapy, redis
  components/postgres/   PostgreSQL StatefulSet (local overlay)
  components/network-policies/  default-deny ingress plus the allowed paths
  overlays/local/        kind / k3s: in-cluster PostgreSQL, Swagger on, HTTP cookies
  overlays/production/   HTTPRoute, HPA (2-10 API pods), PDBs, network policies
  release.sh             pins images and generates Secrets into .release/ (git-ignored)
```

`release.sh` turns an overlay into a deployable kustomization. It pins the
images (by digest in CI) and writes the Secret values to files with mode 0600
under `deploy/k8s/.release/<overlay>/`. It never prints them, and they are never
committed.

### Local cluster (kind)

```sh
kind create cluster --name resonance
docker build -t resonance-api:dev backend
docker build -t resonance-gaanapy:dev infrastructure/gaanapy
kind load docker-image resonance-api:dev resonance-gaanapy:dev --name resonance
API_IMAGE=resonance-api:dev GAANAPY_IMAGE=resonance-gaanapy:dev bash deploy/k8s/release.sh local
kubectl apply -k deploy/k8s/.release/local
kubectl -n resonance rollout status deployment/api
kubectl -n resonance port-forward svc/api 8080:8080
```

The local overlay generates its JWT secret and PostgreSQL password once and
reuses them on later renders, because PostgreSQL reads the password only when it
first initialises its volume.

### Production cluster

Requirements:

- Gateway API CRDs (v1) and a Gateway that serves the public host over HTTPS.
  The HTTPRoute attaches to it, and its namespace must be labelled so that the
  network policy admits it:
  `kubectl label namespace <gateway-namespace> resonance-ingress=allowed`.
  The route removes any client-supplied `X-Real-IP`, so the API rate-limits by
  the right-most `X-Forwarded-For` entry, the one your gateway appends.
- A managed PostgreSQL database (CI tests against 17), given as `RESONANCE_DATABASE_URL`. The API
  runs its migrations at startup; replicas serialise on a PostgreSQL advisory
  lock.
- metrics-server, for the API's HorizontalPodAutoscaler.
- Access to the images. GHCR packages start private. Either make
  `resonance-api` and `resonance-gaanapy` public, or create a pull secret in the
  `resonance` namespace and attach it to the `api` and `gaanapy` service
  accounts (`kubectl patch serviceaccount api -p '{"imagePullSecrets":[{"name":"ghcr"}]}'`).
  Client-side `kubectl apply` keeps fields it did not set.

Redis runs in the cluster with no persistence: it holds only the cache and the
rate-limit counters, never passwords, raw tokens or stream URLs.

To deploy by hand:

```sh
export API_IMAGE=ghcr.io/<owner>/resonance-api@sha256:...
export GAANAPY_IMAGE=ghcr.io/<owner>/resonance-gaanapy@sha256:...
export RESONANCE_JWT_SECRET=... RESONANCE_DATABASE_URL=... RESONANCE_HOST=music.example.com
bash deploy/k8s/release.sh production
kubectl apply -k deploy/k8s/.release/production
```

## CI/CD (GitHub Actions)

Two workflows run on instabox runners (`runs-on: instabox-medium`; each job is
one fresh Ubuntu 24.04 machine with Docker):

- **Backend** (`.github/workflows/backend.yml`): `cargo fmt`, `clippy` and
  `cargo test` against PostgreSQL 17. Runs on pull requests that touch
  `backend/`; Delivery calls it on pushes.
- **Delivery** (`.github/workflows/delivery.yml`):

| Job | Runs on | Does |
| --- | --- | --- |
| `images` | every run | Builds both images once (Buildx with the GitHub Actions cache), scans them with Trivy (fails on fixable CRITICAL findings), uploads them as an artifact. |
| `verify` | every run | actionlint; renders every overlay and a production release; validates them with kubeconform (Gateway API schemas included); runs the Compose stack and a kind cluster from the built images, and runs `deploy/smoke-test.sh` against each. |
| `backend` | pushes | The Backend workflow. |
| `publish` | `main`, `v*` tags | Pushes the tested archives (not a rebuild) to `ghcr.io/<owner>/resonance-{api,gaanapy}` as `sha-<short>`, plus `main`/`latest` or the version. Outputs the digests. |
| `deploy` | after `publish` | In the `production` environment: renders `release.sh production` with the digests, applies it, waits for the rollouts, rolls back on failure, then checks `https://$RESONANCE_HOST/api/v1/health`. Skips with a notice while `KUBE_CONFIG` is unset. |

All third-party actions are pinned by commit SHA. Dependabot
(`.github/dependabot.yml`) proposes updates for them, the base images and the
crates weekly.

### Configure the `production` environment

In the repository's **Settings > Environments**, create `production` (add
required reviewers if each deploy should wait for approval) and set:

| Secret | Value |
| --- | --- |
| `KUBE_CONFIG` | base64 of a kubeconfig (`base64 -w0 kubeconfig`). Use an identity limited to what the manifests create: the `resonance` namespace and, inside it, Deployments, StatefulSets, Services, ServiceAccounts, ConfigMaps, Secrets, HPAs, PDBs, NetworkPolicies and HTTPRoutes. |
| `RESONANCE_JWT_SECRET` | 32+ random characters (`openssl rand -hex 32`). |
| `RESONANCE_DATABASE_URL` | `postgres://user:password@host:5432/resonance?sslmode=require` |
| `RESONANCE_PLAYBACK_SIGNING_SECRET` | Optional, only with `PLAYBACK_MODE=secure_link`. |
| `RESONANCE_POSTGRES_PASSWORD` | Only if you add `components/postgres` to the production overlay. |

| Variable | Value |
| --- | --- |
| `RESONANCE_HOST` | Public host name, e.g. `music.example.com`. Also add it to Firebase **Authentication → Settings → Authorised domains** if the web app is served there. |
| `RESONANCE_GATEWAY_NAME` | Parent Gateway (default `gateway`). |
| `RESONANCE_GATEWAY_NAMESPACE` | Its namespace (default `gateway-system`). |
| `RESONANCE_CORS_ALLOWED_ORIGINS` | Optional, comma-separated browser origins. |

Other API settings (Firebase project, recommendations, playback mode,
quality list, Swagger) live in `deploy/k8s/base/config.env`, overridden by
`deploy/k8s/overlays/production/config.env`.

### Runner usage

A pull request that touches `backend/` uses four instabox machine starts:
`lint` and `test` from Backend, plus `images` and `verify`. A push to `main`
uses six: those four, then `publish` and `deploy`. Jobs wait when the workspace reaches its plan's
limit of machines running at once; `instabox ci` shows why a job waits.
