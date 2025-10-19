defmodule WhatsappBackend.Admin.MetricSnapshot do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}

  schema "admin_metrics" do
    field :date, :date
    field :total_messages, :integer
    field :active_users, :integer
    field :groups, :integer

    timestamps(updated_at: false)
  end

  def changeset(snapshot, attrs) do
    snapshot
    |> cast(attrs, [:date, :total_messages, :active_users, :groups])
    |> validate_required([:date])
    |> unique_constraint(:date)
  end
end
