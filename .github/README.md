# Project Operations

This repository contains a Phoenix backend that powers a WhatsApp-style messaging platform. The instructions below consolidate setup, operations, and testing guidance for contributors and CI/CD tooling.

## Directory layout

- `backend/` — Phoenix application source, Mix project, tests, Dockerfile
- `.env.example` — sample environment configuration shared by Mix and Docker
- `docker-compose.yml` — local orchestration for the backend and service dependencies

## Prerequisites

If you plan to run the application *without* Docker:

- Elixir 1.16.x with Erlang/OTP 26
- PostgreSQL 14+
- Apache Cassandra 4+
- Redis 7+
- MinIO or an S3-compatible object store

For the recommended Docker workflow you only need Docker Engine + Docker Compose v2.

## Environment configuration

Copy the sample env file and adjust secrets and credentials:

```bash
cp .env.example .env
```

The environment variables drive both the Mix runtime (`config/dev.exs`, `config/test.exs`) and the Docker Compose stack. Key variables:

- `POSTGRES_*` — Postgres credentials and connection info, with separate overrides for tests
- `DATABASE_URL` / `TEST_DATABASE_URL` — fully qualified connection strings used by the runtime release and test suite
- `CASSANDRA_NODES` / `CASSANDRA_KEYSPACE` — Cassandra cluster settings
- `REDIS_URL` — presence and rate-limit store
- `S3_*`, `MINIO_*` — media storage configuration
- `SECRET_KEY_BASE`, `GUARDIAN_SECRET`, etc. — crypto secrets (replace in production)

## Docker workflow

> Recommended for consistent local development and automated tests.

1. Ensure `.env` exists and contains the required secrets.
2. Build and start the full stack:

   ```bash
   docker compose up --build -d
   ```

3. Run database migrations inside the release container:

   ```bash
   docker compose run --rm app eval "WhatsappBackend.Release.migrate"
   ```

4. (Optional) Seed data, run manual commands, or open an IEx shell:

   ```bash
   docker compose run --rm app ./release/bin/whatsapp_backend remote
   ```

5. Follow service logs:

   ```bash
   docker compose logs -f app
   ```

### Stopping and cleaning up

```bash
docker compose down
docker compose down -v   # removes volumes/data
```

## Running tests

Tests should execute inside Docker to match the production runtime and avoid local toolchain drift. A dedicated `test-runner` service handles dependency installation, migrations, and the test command in one go:

```bash
docker compose run --rm test-runner
```

The service caches `_build` and `deps` directories via named volumes, so subsequent runs are much faster. For interactive debugging you can drop into a shell with all dependencies available:

```bash
docker compose run --rm --entrypoint /bin/sh test-runner
```

## Local Mix workflow (optional)

When running services manually outside Docker, export the same environment variables or source the `.env` file before invoking Mix:

```bash
export $(grep -v '^#' .env | xargs)
cd backend
mix deps.get
mix ecto.setup
mix test
mix phx.server
```

Ensure Cassandra, Redis, and MinIO endpoints match the configured hostnames.

## Deployment notes

- The `backend/Dockerfile` builds a production release located at `release/bin/whatsapp_backend`.
- Run migrations during deploys with `WhatsappBackend.Release.migrate` (examples above).
- Update secrets before promoting images beyond local development.

## Troubleshooting

- **Postgres auth failures**: confirm `POSTGRES_PASSWORD` (and test overrides) are set in the environment before starting services or running Mix tasks.
- **Cassandra readiness**: the compose file provisions `cassandra-init`; watch logs for the keyspace creation message.
- **Guardian realm warning**: upgrade configuration to use the `:scheme` option in future iterations.
- **Argon2 deprecation**: migrate to `Argon2.hash_pwd_salt/2` soon.
