defmodule MishkaKnowledgeUndoc.Test.Endpoint do
  @moduledoc false
  use Phoenix.Endpoint, otp_app: :mishka_knowledge_undoc
end

defmodule MishkaKnowledgeUndoc.Test.Repo do
  @moduledoc false
  use AshPostgres.Repo, otp_app: :mishka_knowledge_undoc

  def installed_extensions, do: ["ash-functions", "citext"]
  def min_pg_version, do: %Version{major: 16, minor: 0, patch: 0}
end
