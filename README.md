# Squeaky

Sanitise, convert and syntax-highlight user-supplied markup for Rails apps. Written mostly for RISC OS Open but others might find it more generally useful.

* [Textile](https://textile-lang.com) support via [Redcloth](https://github.com/jgarber/redcloth)
* [Markdown](https://www.markdownguide.org/) with GFM extensions and syntax highlighting via [Commonmarker](https://github.com/gjtorikian/commonmarker) -> [Comrak](https://github.com/kivikakk/comrak) -> [Syntect](https://github.com/trishume/syntect), plus [Rouge](https://github.com/rouge-ruby/rouge) to widen supported dialects and a custom `{.foo .bar}` extension above table definitions to set table classes
* Footnote anchors can be made unique per converted text block, for things like forum posts where more than one post in a page might use them
* Auto-link includes truncation of the visual part of common URLs

## Install

Not published to RubyGems, so use:

```ruby
gem 'squeaky', git: 'https://github.com/pond/squeaky.git', tag: 'v1.0.0'
```

## Usage
### Common calls

The default settings convert, auto-link and sanitise the output.

```ruby
Squeaky.process(text, engine: Squeaky::MARKUP_ENGINE_TEXTILE)
Squeaky.process(text, engine: Squeaky::MARKUP_ENGINE_MARKDOWN)
Squeaky.process(text, engine: Squeaky::MARKUP_ENGINE_ASCIIDOC)
```

If you have HTML to sanitise and optionally auto-link, then:

```ruby
# Already HTML: sanitise only, or sanitise + auto-link
Squeaky.process(html)
Squeaky.process(html, autolink: true)
```

For trusted content, e.g. an internal admin CMS where you *do* potentially want things like scripts or iframes:

```ruby
# Trusted content only: no sanitising at all
Squeaky.process(text, engine: Squeaky::MARKUP_ENGINE_TEXTILE, sanitise: false)
```

### Options

In `process`, everything after the `text` parameter is an option:

| Option            | Default                   | Notes                                                            |
|-------------------|---------------------------|------------------------------------------------------------------|
| `engine:`         | `nil` (input is HTML)     | `MARKUP_ENGINE_MARKDOWN`, `_TEXTILE` or `_ASCIIDOC`              |
| `autolink:`       | `true` if an engine given | Runs after conversion                                            |
| `sanitise:`       | `true`                    | `false` is **dangerous**; trusted content only                   |
| `redcloth_*`      | empty                     | Textile only; see `TextFilters::Textile`                         |
| `footnote_id_sfx` | time-based                | Suffix added to footnote ids and hrefs, so pages can mix content |

### Wrappers

There are also some convenience wrappers over `process` that give more clear names:

* `Squeaky.format(text, engine:)` -> full convert, link and sanitise with non-HTML input assumed, so `engine` is mandatory
* `Squeaky.sanitize(html, autolink:)` -> sanitise-only, without any conversion

All methods return plain Strings that are not explicitly marked `html_safe`.

## Converter notes
### Markdown extensions

In more detail, extensions for Markdown are:

* GFM tables, strikethrough, footnotes, description lists.
* Fenced code in languages Commonmarker's highlighter lacks (see `TextFilters::Markdown::ROUGE_LEXERS`) is highlighted by Rouge, with token classes remapped to match Commonmarker's. Ship a stylesheet for those classes in your app.
* Table classes: put `{.foo .bar}` on its own line directly above a table to get `<table class="foo bar">`. Tables without a marker get `listing horizontal bordered striped`.

### AsciiDoc

* Converted by Asciidoctor in `:secure` safe mode: no `include::` directives and no file or URL reads. Raw HTML passthrough blocks still work, but the sanitiser filters those.
* `[source,lang]` blocks are highlighted entirely by Asciidoctor's Rouge support, with token classes then remapped to match Commonmarker's, as with the Rouge additions for Markdown.
* Table classes use AsciiDoc roles: put `[.foo.bar]` above a table. Squeaky's default `listing horizontal bordered striped` classes are not added to AsciiDoc output.
* Lost via sanitising - `video::`, `audio::` and embedded `iframe` macros, interactive checklists (`%interactive`), and `data-lang` attributes.

### Syntax highlighting (Markdown and AsciiDoc only)

For an example of how to generate stylesheets that use the right classes and support light/dark modes, see e.g. the `themes` folder in https://gitlab.riscosopen.org/website/common.

## Development

```
bundle install
bundle exec rake
```

## Licence

MIT.
