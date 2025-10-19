import Config

config :whatsapp_backend, WhatsappBackend.Repo,
  username: System.get_env("POSTGRES_TEST_USER") || System.get_env("POSTGRES_USER") || "postgres",
  password: System.get_env("POSTGRES_TEST_PASSWORD") || System.get_env("POSTGRES_PASSWORD") || "",
  hostname: System.get_env("POSTGRES_TEST_HOST") || System.get_env("POSTGRES_HOST") || "localhost",
  database: System.get_env("POSTGRES_TEST_DB") || "whatsapp_test",
  port: String.to_integer(System.get_env("POSTGRES_TEST_PORT") || System.get_env("POSTGRES_PORT") || "5432"),
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: String.to_integer(System.get_env("POSTGRES_TEST_POOL_SIZE") || "5")

config :whatsapp_backend, WhatsappBackendWeb.Endpoint,
  http: [port: 4002],
  server: false

config :logger, level: :warning

config :whatsapp_backend, WhatsappBackend.Oban,
  repo: WhatsappBackend.Repo,
  queues: false,
  plugins: false
