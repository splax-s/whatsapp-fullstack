defmodule WhatsappBackend.Guardian do
  use Guardian, otp_app: :whatsapp_backend

  alias WhatsappBackend.Users

  def subject_for_token(%{id: id}, _claims), do: {:ok, id}
  def subject_for_token(_, _), do: {:error, :unknown_resource}

  def resource_from_claims(%{"sub" => id}) do
    case Users.get_user(id) do
      nil -> {:error, :not_found}
      user -> {:ok, user}
    end
  end

  def resource_from_claims(_), do: {:error, :missing_subject}
end
