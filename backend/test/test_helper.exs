ExUnit.start()
Ecto.Adapters.SQL.Sandbox.mode(WhatsappBackend.Repo, :manual)

Mox.defmock(WhatsappBackend.Media.StorageMock, for: WhatsappBackend.Media.Storage)
Application.put_env(:whatsapp_backend, :media_storage, WhatsappBackend.Media.StorageMock)
