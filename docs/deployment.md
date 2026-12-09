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

The databases sit on an `internal` network with no outbound access. Only
GaanaPy (for the provider) and nginx (for its published port) also join
`egress`.

### Licensed media (optional)

With `PLAYBACK_MODE=secure_link`, `PLAYBACK_SIGNING_SECRET` set (16+
characters) and `PLAYBACK_MEDIA_BASE_URL=https://<host>/media`, nginx serves
`MEDIA_DIR/<seokey>/<file>` (mounted read-only) to holders of a valid,
unexpired link that the API signed. Only put media there that you are licensed
to distribute. Every other mode answers 404 under `/media/`.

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
| `RESONANCE_HOST` | Public host name, e.g. `music.example.com`. |
| `RESONANCE_GATEWAY_NAME` | Parent Gateway (default `gateway`). |
| `RESONANCE_GATEWAY_NAMESPACE` | Its namespace (default `gateway-system`). |
| `RESONANCE_CORS_ALLOWED_ORIGINS` | Optional, comma-separated browser origins. |

Other API settings (playback mode, quality list, Swagger) live in
`deploy/k8s/overlays/production/config.env`.

### Runner usage

A pull request that touches `backend/` uses four instabox machine starts:
`lint` and `test` from Backend, plus `images` and `verify`. A push to `main`
uses six: those four, then `publish` and `deploy`. Jobs wait when the workspace reaches its plan's
limit of machines running at once; `instabox ci` shows why a job waits.
