defmodule WhatsappBackend.Release do
  @moduledoc "Helpers for running Ecto migrations in release mode."

  @app :whatsapp_backend

  def migrate do
    load_app()

    for repo <- repos() do
      {:ok, _, _} = Ecto.Migrator.with_repo(repo, &Ecto.Migrator.run(&1, :up, all: true))
    end
  end

  def cassandra_migrate(opts \\ []) do
    load_app()

    WhatsappBackend.Cassandra.Migrations.migrate(opts)
  end

  def rollback(repo, version) do
    load_app()

    {:ok, _, _} = Ecto.Migrator.with_repo(repo, &Ecto.Migrator.run(&1, :down, to: version))
  end

  defp repos do
    Application.fetch_env!(@app, :ecto_repos)
  end

  defp load_app do
    Application.load(@app)
    ensure_started(:telemetry)
  end

  defp ensure_started(app) do
    case Application.ensure_all_started(app) do
      {:ok, _} -> :ok
      {:error, {:already_started, _}} -> :ok
      {:error, reason} -> raise "could not start #{app}: #{inspect(reason)}"
    end
  end
end
