defmodule Puller.MixProject do
  use Mix.Project

  def project do
    [
      app: :puller,
      description: "Pull-based task processing model",
      version: "0.0.2",
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      name: "Puller",
      source_url: "https://github.com/dvolkow/puller",
      homepage_url: "https://github.com/dvolkow/puller",
      elixirc_paths: elixirc_paths(Mix.env()),
      docs: [
        main: "Puller",
        extras: ["README.md", "LICENSE"]
      ]
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      {:telemetry, "~> 1.0"}
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]
end
