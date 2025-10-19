defmodule WhatsappBackendWeb.ErrorView do
  use WhatsappBackendWeb, :view

  def render("404.json", _assigns), do: %{error: "Not found"}
  def render("500.json", _assigns), do: %{error: "Internal server error"}
  def render("401.json", _assigns), do: %{error: "Unauthorized"}
  def render("403.json", _assigns), do: %{error: "Forbidden"}

  def template_not_found(_template, assigns) do
    render("500.json", assigns)
  end
end
