defmodule MishkaKnowledgeUndoc.Hook do
  @moduledoc """
  Adds `MishkaKnowledgeUndoc.Parser` on Automation's `"knowledge:parsers"` event.

  It goes before the core's parsers: Automation reads a file with the first one
  that names its type, and the core's `pdf` names the same one.
  """
  use MishkaInstaller.Event.Hook, event: "knowledge:parsers", initial: %{priority: 50}

  @impl true
  def call(%{modules: modules} = data),
    do: {:reply, %{data | modules: [MishkaKnowledgeUndoc.Parser | modules]}}
end
