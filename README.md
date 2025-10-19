# WhatsApp Backend

Production-grade Phoenix backend that powers a WhatsApp-like messaging system. It integrates Postgres for relational data, Cassandra for chat payloads, Redis for presence and rate limiting, MinIO/S3 for media storage, Guardian for JWT auth, and Oban for background processing.

## Stack

- **Elixir / Phoenix 1.7** for the HTTP + WebSocket API
- **PostgreSQL** for user, session, and index storage
- **Apache Cassandra** for immutable chat message history
- **Redis** for presence, typing signals, and rate limits
- **MinIO (S3 compatible)** for encrypted media uploads
- **Oban** for analytics and media background jobs

## Prerequisites (local dev)

Install the following locally if you prefer running services without Docker:

- Elixir 1.16 + Erlang/OTP 26
- PostgreSQL 14+
- Apache Cassandra 4+
- Redis 7+
- MinIO or another S3-compatible bucket

Copy the sample environment file and customise values as needed:

```bash
cp .env.example .env
```

The backend reads credentials from the environment; exporting the variables in your shell (or using a manager such as `direnv`) will allow `mix` tasks to work without Docker.

## Local development workflow

```bash
cd backend
mix deps.get
MIX_ENV=dev mix ecto.setup
mix test
mix phx.server
```

Running `mix ecto.setup` (or `mix ecto.seed`) now bootstraps an administrator account using the environment variables `ADMIN_EMAIL`, `ADMIN_PASSWORD`, and `ADMIN_ROLE` (defaults: `ops@signalstack.dev` / `supersecureops!` / `super_admin`). Adjust these values in `.env` before seeding in non-development environments.

By default the development config expects the supporting services to be reachable via the hostnames in `.env`. Adjust `POSTGRES_HOST`, `CASSANDRA_NODES`, `REDIS_URL`, and the S3 variables to match your environment.

## Docker-based workflow

1. Copy `.env.example` to `.env` and update secrets (`SECRET_KEY_BASE`, salts, Guardian secrets, password choices, etc.).
2. Build and start the full stack:

   ```bash
   docker compose up --build -d
   ```

3. Run database migrations inside the release container once the services are healthy:

   ```bash
   docker compose run --rm app ./release/bin/whatsapp_backend eval "WhatsappBackend.Release.migrate"
   docker compose run --rm app ./release/bin/whatsapp_backend eval "WhatsappBackend.Release.cassandra_migrate"
   ```

4. Tail logs or watch a specific service:

   ```bash
   docker compose logs -f app
   ```

Services exposed by `docker-compose.yml`:

- Phoenix API on http://localhost:4000
- PostgreSQL on localhost:5432
- Cassandra CQL on localhost:9042
- Redis on localhost:6379
- MinIO object storage + console on http://localhost:9000 (console 9001)

The Cassandra service is tuned for local development to stay light on CPU and memory. The `.env` file exposes knobs you can tweak:

- `CASSANDRA_CPUS_LIMIT` (default `0.75`) constrains how much CPU the container can consume.
- `CASSANDRA_MEM_LIMIT` (default `1g`) sets the container memory ceiling.
- `CASSANDRA_MAX_HEAP` / `CASSANDRA_HEAP_NEW` adjust the JVM heap sizes (defaults `512M` / `128M`).
- `CASSANDRA_AVAILABLE_PROCESSORS` (default `1`) limits Cassandra's thread pools.

Raise these values if you notice Cassandra struggling with larger data sets, or lower them further to prioritise other services on constrained machines.

## Running tests

The test configuration also reads from the same environment variables. When running tests against Docker Compose services, export the matching host values, e.g.:

```bash
export POSTGRES_TEST_HOST=localhost
export POSTGRES_TEST_PASSWORD=postgres
mix test
```

## Releasing

The provided `backend/Dockerfile` builds a self-contained release. For manual deployments you can use the generated release commands directly:

```bash
./release/bin/whatsapp_backend start
./release/bin/whatsapp_backend eval "WhatsappBackend.Release.migrate"
./release/bin/whatsapp_backend eval "WhatsappBackend.Release.cassandra_migrate"
```

## Next steps

- Add CI to run `mix test` against the Docker services
- Expand the test suite beyond the existing media storage coverage
- Scaffold the Next.js clients and wire them into the same Docker Compose network
