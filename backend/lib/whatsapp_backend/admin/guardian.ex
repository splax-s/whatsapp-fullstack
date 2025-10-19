defmodule WhatsappBackend.Admin.Guardian do
  use Guardian, otp_app: :whatsapp_backend

  alias WhatsappBackend.Admin.AdminUser
  alias WhatsappBackend.Repo

  def subject_for_token(%AdminUser{id: id}, _claims), do: {:ok, id}
  def subject_for_token(_, _), do: {:error, :unknown_resource}

  def resource_from_claims(%{"sub" => id}) do
    case Repo.get(AdminUser, id) do
      nil -> {:error, :not_found}
      admin -> {:ok, admin}
    end
  end

  def resource_from_claims(_), do: {:error, :missing_subject}
end
