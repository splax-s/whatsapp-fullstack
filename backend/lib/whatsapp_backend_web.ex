defmodule WhatsappBackendWeb do
  def controller do
    quote do
      use Phoenix.Controller, namespace: WhatsappBackendWeb
      import Plug.Conn
      use Gettext, backend: WhatsappBackendWeb.Gettext
      alias WhatsappBackendWeb.Router.Helpers, as: Routes
    end
  end

  def router do
    quote do
      use Phoenix.Router

      import Plug.Conn
      import Phoenix.Controller
    end
  end

  def channel do
    quote do
      use Phoenix.Channel
      use Gettext, backend: WhatsappBackendWeb.Gettext
    end
  end

  def view do
    quote do
      use Phoenix.View,
        root: "lib/whatsapp_backend_web/templates",
        namespace: WhatsappBackendWeb

      import Phoenix.Controller, only: [get_flash: 1, get_flash: 2, view_module: 1, view_template: 1]
      use Gettext, backend: WhatsappBackendWeb.Gettext
    end
  end

  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
