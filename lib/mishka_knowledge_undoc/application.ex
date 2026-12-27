defmodule MishkaKnowledgeUndoc.Application do
  @moduledoc false
  use Application

  # The hook registers itself on its event once it starts.
  @impl true
  def start(_type, _args) do
    Supervisor.start_link([MishkaKnowledgeUndoc.Hook],
      strategy: :one_for_one,
      name: MishkaKnowledgeUndoc.Supervisor
    )
  end
end
