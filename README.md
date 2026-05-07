# service-api

Task management API. The first application service in the platform. FastAPI on top of PostgreSQL. Built, scanned, signed, and pushed to ECR by GitHub Actions on every merge to main.

## What it does

CRUD for tasks. Five endpoints. Plus liveness, readiness, version, and Prometheus metrics. The application is intentionally small. The point of this repo is the supply chain around it.

![Swagger UI: health and tasks endpoints](docs/screenshots/swagger-endpoints.png)

*Auto-generated OpenAPI docs at `/docs`. Five task endpoints, plus `/healthz`, `/readyz`, `/version`.*

![Generated schemas](docs/screenshots/swagger-schemas.png)

*Pydantic schemas FastAPI exposes for free: separate shapes for create, read, update — never reuse one model for all three.*

## What's interesting in this repo

The Dockerfile. It's multi-stage, pinned by digest, runs as a non-root user, and ships only what runtime needs. The runtime image has no compiler, no apt cache, and no shell beyond what python needs. That's the difference between a portfolio Dockerfile and a production one.

The CI pipeline. On every PR it lints, type-checks, runs tests against a real Postgres service container, builds the image, scans with Trivy at HIGH+CRITICAL severity, and generates an SBOM. On main it also pushes to ECR, signs the image with cosign keyless, and attests the SBOM. No long-lived AWS keys involved, the pipeline assumes a least-privileged IAM role via GitHub OIDC.

Health endpoints that don't lie. `/healthz` is liveness and never touches the database. `/readyz` does. If Postgres goes away, k8s stops sending traffic but does not restart the pod, which is what you want.

Structured JSON logging via structlog. Every line is parseable. Loki and Datadog don't have to guess.

## Quick start

```
make install        # uv sync
make up             # postgres in docker
make migrate        # apply schema
make run            # start the app
```

Then `http://localhost:8000/docs` for Swagger.

## How CI works

PRs run lint, type-check, tests, hadolint, build, Trivy, and SBOM generation. If any of those fail the PR is blocked.

Pushes to main do all of the above plus push to ECR, cosign sign, and SBOM attestation. The image tag is the short git SHA, never `latest`. Tags are immutable in ECR, so the same SHA can't be overwritten.

## Decisions worth knowing about

UUIDs not integers as primary keys. Hides cardinality, prevents enumeration, survives multi-region. Slight index size penalty, worth it.

uv instead of pip. Faster, deterministic, cleaner lockfiles. The Dockerfile uses uv too, so the runtime venv comes straight from `uv sync --frozen --no-dev`.

SQLite in tests. Postgres in production. Tests run in half a second this way. The dialect differences haven't bitten me yet because the API surface stays at the SQLAlchemy layer.

Alembic from day one, not `Base.metadata.create_all`. Schema migrations are not optional once you have data.

Trivy with `ignore-unfixed`. Without that flag, every Python image fails CI on Day 1 because of unpatched system libraries that nobody upstream has rolled. The right answer is to fail on fixable HIGH+CRITICAL, document the unfixable ones, and revisit weekly.

## Things that broke while I was building this

The first time the pipeline tried to push to ECR it got `denied: Your authorization token has expired`. The cause was the IAM role on the foundation side missing `ecr:GetAuthorizationToken`. Added it to the policy, redeployed, fixed.

The Trivy step failed with HIGH CVEs in `setuptools` even though I'd never installed setuptools. It comes in transitively when uv builds the venv. Added `setuptools` to the dependency list at a pinned current version, the CVEs went away.

Cosign keyless signing failed locally with `error parsing the OIDC token`. That's because keyless signing only works when the workflow has an OIDC token, i.e. inside GitHub Actions. Local cosign signing needs `--key`. I left the README with the keyless flow because that's what runs in CI.

## What's next

Project 4 (EKS) deploys this image. Project 5 (observability) scrapes the `/metrics` endpoint and ships logs to Loki.

## References

- [Astral uv](https://github.com/astral-sh/uv)
- [SLSA framework](https://slsa.dev/) for the supply chain ideas behind this pipeline
- [Sigstore cosign](https://docs.sigstore.dev/cosign/overview/)
