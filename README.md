# mishka_knowledge_undoc

A PDF reader for the Knowledge part of
[Mishka Automation](https://github.com/mishka-group/mishka_automation), built on
[undoc](https://hex.pm/packages/undoc). It runs in Elixir: there is no NIF and
nothing to install on the server.

## Install

Add it to the `mix.exs` of the site, next to `mishka_automation`:

```elixir
{:mishka_knowledge_undoc, github: "eduardperreca/mishka_knowledge_undoc"}
```

Run `mix deps.get` and restart. The package registers itself; there is no
config and no migration. Settings, Knowledge, "Reading files" then lists
"PDF (undoc)".

If the site takes `mishka_automation` from a place other than its GitHub
repository, such as a local path, add `override: true` to that line.

It is not on Hex yet, because `mishka_automation` is not, and Hex accepts no
package that depends on a git repository.

## What it reads

- Text, as paragraphs.
- Tables, as table blocks. They are found from the lines around the cells, or
  from text that lines up in three or more columns.

It answers an error, with a sentence for the person who added the file, when:

- the PDF has no text, such as a scan. There is no OCR;
- the PDF is encrypted, also when it opens without a password;
- the file is damaged;
- the file or its text is over `:max_bytes`, 20 MB by default;
- the file takes longer than `:timeout`, 30 seconds by default. The process that
  reads it is killed.

## One reader per type

Automation today reads a file with the first parser that names its type, and
does not try a second one. This package puts its parser before the core's `pdf`
(`pdftotext`), so once it is installed undoc reads every PDF, and a PDF it
cannot read fails, even if `pdftotext` could read it. Trying the next reader is
planned in
[mishka_automation#254](https://github.com/mishka-group/mishka_automation/issues/254).

To go back to `pdftotext`, stop the plugin `MishkaKnowledgeUndoc.Hook` or remove
the package.

The site cannot set the two limits yet: Automation passes no options to a PDF
parser. They are read from the options, as the issue plans.

## Tests

```
mix deps.get
mix test
```

The tests run against the real Mishka Automation, which takes several minutes to
compile the first time. They need no database.

## License

MIT
