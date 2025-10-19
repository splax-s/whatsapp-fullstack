import Config

config :whatsapp_backend,
  ecto_repos: [WhatsappBackend.Repo],
  generators: [binary_id: true]

config :whatsapp_backend, WhatsappBackendWeb.Endpoint,
  url: [host: "localhost"],
  render_errors: [view: WhatsappBackendWeb.ErrorView, accepts: ~w(json), layout: false],
  pubsub_server: WhatsappBackend.PubSub,
  http: [ip: {0, 0, 0, 0}, port: 4000],
  adapter: Bandit.PhoenixAdapter,
  secret_key_base: System.get_env("SECRET_KEY_BASE") || "insecure_dev_secret",
  live_view: [signing_salt: System.get_env("LIVE_VIEW_SALT") || "salt"]

config :whatsapp_backend, WhatsappBackend.Guardian,
  issuer: "whatsapp_backend",
  secret_key: System.get_env("GUARDIAN_SECRET") || "insecure_guardian_secret"

config :whatsapp_backend, WhatsappBackend.Admin.Guardian,
  issuer: "whatsapp_backend_admin",
  secret_key: System.get_env("ADMIN_GUARDIAN_SECRET") || "insecure_admin_secret"

config :whatsapp_backend, WhatsappBackend.Oban,
  repo: WhatsappBackend.Repo,
  queues: [default: 50, analytics: 10, media: 10],
  plugins: [Oban.Plugins.Pruner]

config :whatsapp_backend, WhatsappBackend.Cassandra,
  nodes: String.split(System.get_env("CASSANDRA_NODES") || "cassandra", ","),
  keyspace: System.get_env("CASSANDRA_KEYSPACE") || "whatsapp"

config :whatsapp_backend, WhatsappBackend.Redis,
  url: System.get_env("REDIS_URL") || "redis://redis:6379/0"

config :whatsapp_backend, WhatsappBackend.Media.S3,
  bucket: System.get_env("S3_BUCKET") || "whatsapp-media",
  upload_host: System.get_env("S3_HOST") || "http://minio:9000",
  region: System.get_env("S3_REGION") || "us-east-1"

config :whatsapp_backend, :encryption_secret,
  System.get_env("ENCRYPTION_SECRET") || :crypto.strong_rand_bytes(32)

config :whatsapp_backend, :media_storage, WhatsappBackend.Media.ExAwsStorage

config :ex_aws,
  json_codec: Jason,
  access_key_id: [{:system, "MINIO_ACCESS_KEY"}, :instance_role],
  secret_access_key: [{:system, "MINIO_SECRET_KEY"}, :instance_role],
  region: System.get_env("S3_REGION") || "us-east-1"

config :phoenix, :json_library, Jason

config :hammer,
  backend: {Hammer.Backend.ETS, [expiry_ms: 60_000 * 10, cleanup_interval_ms: 60_000]}

config :whatsapp_backend, WhatsappBackendWeb.Gettext, default_locale: "en"

config :logger, level: :info

import_config "#{config_env()}.exs"
