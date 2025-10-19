defmodule WhatsappBackend.Admin do
  @moduledoc "Admin domain entry point."

  alias WhatsappBackend.Admin.{Auth, Analytics}

  defdelegate login(attrs), to: Auth
  defdelegate dashboard_metrics(), to: Analytics
end
