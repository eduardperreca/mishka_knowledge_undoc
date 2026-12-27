defmodule MishkaKnowledgeUndoc.Parser do
  @moduledoc """
  The Knowledge parser `undoc`: a PDF's text and tables, read by `Undoc` inside
  the BEAM.

  Undoc answers Markdown, and Automation's own Markdown parser turns it into
  blocks. The options are the limits of the core's `pdf` parser:

    * `:max_bytes` - the most bytes the file, and the Markdown read from it, may
      have. 20 MB by default.
    * `:timeout` - the most milliseconds a file may take. 30 seconds by default.
  """
  use MishkaAutomation.Knowledge.Parser,
    key: "undoc",
    label: "PDF (undoc)",
    summary: "Reads a PDF's text and tables in Elixir, with no tool on the server.",
    media_types: ["application/pdf"]

  alias MishkaAutomation.Knowledge.Parser.Markdown

  @max_bytes 20_000_000
  @timeout 30_000

  @impl true
  def parse(binary, options) when is_binary(binary) do
    max_bytes = options[:max_bytes] || @max_bytes

    if byte_size(binary) > max_bytes,
      do: {:error, "The PDF is too large to read."},
      else: read(binary, max_bytes, options[:timeout] || @timeout)
  end

  # In a process of its own, so that a file past its time can be stopped. The
  # process is linked: it also ends when the caller is killed.
  defp read(binary, max_bytes, timeout) do
    task = Task.async(fn -> blocks(binary, max_bytes) end)

    case Task.yield(task, timeout) || Task.shutdown(task, :brutal_kill) do
      {:ok, answer} -> answer
      _stopped -> {:error, "The PDF took too long to read."}
    end
  end

  defp blocks(binary, max_bytes) do
    case Undoc.convert(binary, format: :pdf) do
      {:ok, markdown} when byte_size(markdown) > max_bytes ->
        {:error, "The PDF's text is too long to keep."}

      {:ok, ""} ->
        {:error, sentence(:no_text)}

      {:ok, markdown} ->
        Markdown.parse(markdown, %{})

      {:error, error} ->
        {:error, sentence(error.reason)}
    end
  end

  defp sentence(:no_text),
    do: "The PDF has no text to read. It may hold only pictures of pages."

  defp sentence(:encrypted), do: "The PDF is encrypted, so undoc cannot read it."
  defp sentence(:too_large), do: "The PDF unpacks to more data than undoc accepts."
  defp sentence(_malformed), do: "The PDF is damaged, or is not a PDF."
end
