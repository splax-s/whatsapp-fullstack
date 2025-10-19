import Config

config :whatsapp_backend, WhatsappBackend.Repo,
  ssl: false,
  url: System.get_env("DATABASE_URL"),
  pool_size: String.to_integer(System.get_env("POOL_SIZE") || "20")

config :whatsapp_backend, WhatsappBackendWeb.Endpoint,
  server: true,
  url: [host: System.get_env("BACKEND_HOST"), port: 443],
  http: [ip: {0, 0, 0, 0}, port: String.to_integer(System.get_env("PORT") || "4000")],
  secret_key_base: System.fetch_env!("SECRET_KEY_BASE")

config :logger, level: :info
