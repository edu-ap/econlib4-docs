defmodule EconLib4Docs.MixProject do
  use Mix.Project

  def project do
    [
      app: :econlib4_docs,
      version: "0.1.0",
      elixir: "~> 1.14",
      start_permanent: false,
      deps: []
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end
end
