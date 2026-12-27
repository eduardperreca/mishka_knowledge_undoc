defmodule MishkaKnowledgeUndoc.ParserTest do
  # The host's own test kit: the parser's names, and an answer for any input.
  use MishkaAutomation.Test.KnowledgeParserCase, module: MishkaKnowledgeUndoc.Parser
  use ExUnit.Case, async: true

  alias MishkaAutomation.Knowledge.Parser, as: Contract
  alias MishkaKnowledgeUndoc.Parser

  # Through the host's own door, which drops blocks of an unknown shape.
  defp parse(binary, options \\ %{}), do: Contract.parse(Parser, binary, options)

  defp fixture(name), do: File.read!(Path.join("test/fixtures", name))

  # A one-page PDF that draws `content`. There is no xref table: undoc finds the
  # objects without one.
  defp pdf(content, filter \\ "") do
    """
    %PDF-1.4
    1 0 obj
    << /Type /Catalog /Pages 2 0 R >>
    endobj
    2 0 obj
    << /Type /Pages /Kids [3 0 R] /Count 1 >>
    endobj
    3 0 obj
    << /Type /Page /Parent 2 0 R /Contents 4 0 R
       /Resources << /Font << /F1 << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> >> >> >>
    endobj
    4 0 obj
    << /Length #{byte_size(content)} #{filter} >>
    stream
    #{content}
    endstream
    endobj
    trailer
    << /Root 1 0 R >>
    """
  end

  defp line(text), do: "BT /F1 12 Tf 72 720 Td (#{text}) Tj ET\n"

  # Takes undoc far longer than the limits below.
  defp slow, do: "slow" |> line() |> String.duplicate(200_000) |> pdf()

  test "reads a PDF of paragraphs" do
    assert {:ok, %{blocks: blocks}} = parse(fixture("test.pdf"))
    assert Enum.any?(blocks, &(&1.type == :paragraph and &1.text =~ "Large language models"))
  end

  test "reads a PDF of tables into table blocks" do
    assert {:ok, %{blocks: blocks}} = parse(fixture("movie-theater-booking-2024.pdf"))
    assert [%{header: header, rows: rows} | _] = Enum.filter(blocks, &(&1.type == :table))
    assert Enum.all?(rows, &(length(&1) == length(header)))
  end

  test "reads a PDF made by hand" do
    assert {:ok, %{blocks: [%{type: :paragraph, text: "Refunds take 14 days."}]}} =
             parse(pdf(line("Refunds take 14 days.")))
  end

  test "a page with no text is an error, so that another reader can be tried" do
    assert {:error, "The PDF has no text" <> _} = parse(pdf("0 0 612 792 re f"))
  end

  test "an encrypted file is an error" do
    locked =
      String.replace(pdf(""), "/Root 1 0 R", "/Root 1 0 R /Encrypt << /Filter /Standard >>")

    assert {:error, "The PDF is encrypted" <> _} = parse(locked)
  end

  test "a broken file is an error" do
    damaged = "The PDF is damaged, or is not a PDF."
    assert parse("") == {:error, damaged}
    assert parse("%PDF-1.7\n\xFF\xFE\x00") == {:error, damaged}
    assert parse(binary_part(fixture("test.pdf"), 0, 2_000)) == {:error, damaged}
  end

  test "max_bytes stops a large file, and a text larger than its file" do
    file = fixture("test.pdf")
    assert parse(file, %{max_bytes: 1_000}) == {:error, "The PDF is too large to read."}
    assert {:ok, _parsed} = parse(file, %{max_bytes: byte_size(file)})

    packed = pdf(:zlib.compress(String.duplicate(line("words"), 500)), "/Filter /FlateDecode")
    assert {:ok, _parsed} = parse(packed)

    assert parse(packed, %{max_bytes: byte_size(packed)}) ==
             {:error, "The PDF's text is too long to keep."}
  end

  test "timeout ends the work and leaves no process" do
    slow = slow()
    before = Process.list()
    started = System.monotonic_time(:millisecond)

    assert parse(slow, %{timeout: 50}) == {:error, "The PDF took too long to read."}

    assert System.monotonic_time(:millisecond) - started < 2_000
    assert undoc_processes(before) == []
    assert Process.info(self(), :messages) == {:messages, []}
  end

  test "the work ends when its caller is killed" do
    slow = slow()
    caller = spawn(fn -> parse(slow) end)
    task = linked(caller)
    ref = Process.monitor(task)

    Process.exit(caller, :kill)
    assert_receive {:DOWN, ^ref, :process, ^task, :killed}, 2_000
  end

  defp linked(caller) do
    case Process.info(caller, :links) do
      {:links, [task]} -> task
      {:links, []} -> linked(caller)
    end
  end

  # Those this test started since `before` that still run.
  defp undoc_processes(before) do
    for pid <- Process.list() -- before,
        {:dictionary, words} <- [Process.info(pid, :dictionary)],
        self() in Keyword.get(words, :"$callers", []),
        do: pid
  end
end
