defmodule WhatsappBackendWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :whatsapp_backend

  @session_options [store: :cookie, key: "_whatsapp_backend_key", signing_salt: "N0TSECURE"]

  socket "/socket", WhatsappBackendWeb.UserSocket,
    websocket: [connect_info: [session: @session_options]]

  plug Plug.Static,
    at: "/",
    from: :whatsapp_backend,
    gzip: false,
    only: ~w(assets)

  plug Plug.RequestId
  plug Plug.Telemetry, event_prefix: [:phoenix, :endpoint]
  plug Plug.Parsers,
    parsers: [:urlencoded, :multipart, :json],
    pass: ["*/*"],
    json_decoder: Jason

  plug Plug.MethodOverride
  plug Plug.Head

  plug CORSPlug, origin: "*"

  plug Plug.Session, @session_options

  plug WhatsappBackendWeb.Router
end
