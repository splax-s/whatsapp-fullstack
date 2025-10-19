defmodule WhatsappBackend.Auth.Pipeline do
  use Guardian.Plug.Pipeline,
    otp_app: :whatsapp_backend,
    module: WhatsappBackend.Guardian,
    error_handler: WhatsappBackend.Auth.ErrorHandler

  plug Guardian.Plug.VerifyHeader, scheme: "Bearer"
  plug Guardian.Plug.EnsureAuthenticated
  plug Guardian.Plug.LoadResource
end
