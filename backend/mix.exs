defmodule WhatsappBackend.MixProject do
  use Mix.Project

  def project do
    [
      app: :whatsapp_backend,
  version: "0.1.0",
  elixir: "~> 1.16",
  elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      dialyzer: [plt_add_apps: [:mix]]
    ]
  end

  def application do
    [
      mod: {WhatsappBackend.Application, []},
  extra_applications: [:logger, :runtime_tools, :os_mon, :telemetry_poller]
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      {:phoenix, "~> 1.7.10"},
      {:phoenix_ecto, "~> 4.4"},
      {:ecto_sql, "~> 3.10"},
      {:postgrex, ">= 0.0.0"},
      {:phoenix_pubsub, "~> 2.1"},
      {:phoenix_view, "~> 2.0"},
      {:phoenix_html, "~> 3.3"},
      {:phoenix_live_view, "~> 0.20"},
      {:phoenix_live_dashboard, "~> 0.8"},
      {:telemetry_metrics, "~> 0.6"},
      {:telemetry_poller, "~> 1.0"},
      {:gettext, "~> 0.23"},
      {:jason, "~> 1.4"},
      {:plug_cowboy, "~> 2.6"},
  {:guardian, "~> 2.3"},
      {:argon2_elixir, "~> 4.0"},
      {:oban, "~> 2.17"},
      {:xandra, "~> 0.17"},
      {:redix, "~> 1.3"},
      {:ex_aws, "~> 2.5"},
      {:ex_aws_s3, "~> 2.5"},
      {:sweet_xml, "~> 0.7"},
      {:hackney, "~> 1.18"},
      {:castore, "~> 1.0"},
      {:finch, "~> 0.16"},
  {:bandit, "~> 1.5"},
  {:cors_plug, "~> 3.0"},
  {:hammer, "~> 6.1"},
  {:sobelow, "~> 0.12", only: [:dev, :test], runtime: false},
  {:mox, "~> 1.0", only: :test},
  {:credo, "~> 1.7", only: [:dev, :test], runtime: false}
    ]
  end

  defp aliases do
    [
      "ecto.setup": ["ecto.create", "ecto.migrate"],
      "ecto.reset": ["ecto.drop", "ecto.setup"],
    test: ["ecto.create --quiet", "ecto.migrate --quiet", "test"]
    ]
  end
end
