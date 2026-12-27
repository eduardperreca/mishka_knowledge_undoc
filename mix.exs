defmodule MishkaKnowledgeUndoc.MixProject do
  use Mix.Project

  @version "0.1.0"
  @source_url "https://github.com/eduardperreca/mishka_knowledge_undoc"

  def project do
    [
      app: :mishka_knowledge_undoc,
      version: @version,
      elixir: "~> 1.20",
      deps: deps(),
      elixirc_paths: elixirc_paths(Mix.env()),
      # The parser is tested without starting the CMS, which needs a database.
      aliases: [test: ["test --no-start"]],
      description: "Reads PDFs into Mishka Automation's Knowledge with undoc, in Elixir only.",
      package: [
        licenses: ["MIT"],
        links: %{"GitHub" => @source_url},
        files: ~w(lib mix.exs README.md LICENSE CHANGELOG.md .formatter.exs)
      ],
      source_url: @source_url
    ]
  end

  def application, do: [mod: {MishkaKnowledgeUndoc.Application, []}]

  defp elixirc_paths(:prod), do: ["lib"]
  defp elixirc_paths(_env), do: ["lib", "test/support"]

  defp deps do
    [
      {:undoc, "~> 0.2"},
      # Not on Hex yet, and Hex takes no package with a git dependency: this
      # becomes a version requirement once it is.
      {:mishka_automation, github: "mishka-group/mishka_automation"},
      # Automation names it optional but does not compile without it. A site has
      # it from the CMS.
      {:mishka_cms_builder, "~> 0.0.6-alpha.2", only: [:dev, :test]},
      # The same override as Automation's and the CMS's own.
      {:bcrypt_elixir, "~> 4.0", override: true, only: [:dev, :test]}
    ]
  end
end
