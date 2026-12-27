defmodule MishkaKnowledgeUndoc.HookTest do
  use ExUnit.Case, async: false

  alias MishkaAutomation.Knowledge.{Capture, Parser}

  # Only the installer runs, which calls the hooks of an event: no CMS, no
  # database.
  setup_all do
    {:ok, _apps} = Application.ensure_all_started(:mishka_installer)

    # What the installer leaves out of its own tree when it is built for :test.
    for child <- MishkaCmsCore.Application.installer_children(),
        do: {:ok, _pid} = Supervisor.start_child(MishkaInstaller.Supervisor, child)

    :ok
  end

  test "the application puts undoc before the core's PDF parser" do
    assert Parser.for_media_type("application/pdf") == Parser.Pdf

    {:ok, _supervisor} = MishkaKnowledgeUndoc.Application.start(:normal, [])
    wait_until(fn -> Parser.for_media_type("application/pdf") == MishkaKnowledgeUndoc.Parser end)

    assert Parser.Pdf in MishkaAutomation.Plugins.all(:knowledge_parsers)
    assert Parser.for_media_type("text/markdown") == Parser.Markdown

    # A capture asks this of a new file before it is stored.
    assert Capture.readable("application/pdf", File.read!("test/fixtures/test.pdf")) == :ok

    assert %{sentence: nil} =
             Enum.find(Parser.states(), &(&1.module == MishkaKnowledgeUndoc.Parser))
  end

  defp wait_until(done?, tries \\ 100) do
    cond do
      done?.() -> :ok
      tries == 0 -> flunk("the hook did not register")
      true -> Process.sleep(50) && wait_until(done?, tries - 1)
    end
  end
end
