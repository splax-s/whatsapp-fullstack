defmodule WhatsappBackend.Repo do
  use Ecto.Repo,
    otp_app: :whatsapp_backend,
    adapter: Ecto.Adapters.Postgres
end
