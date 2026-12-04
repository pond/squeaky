RSpec.describe Squeaky do
  let(:markdown) { Squeaky::MARKUP_ENGINE_MARKDOWN }
  let(:textile)  { Squeaky::MARKUP_ENGINE_TEXTILE }
  let(:asciidoc) { Squeaky::MARKUP_ENGINE_ASCIIDOC }

  describe '.process without an engine (HTML in)' do
    it 'sanitises' do
      html = described_class.process('<p>hi</p><script>alert(1)</script>')

      expect(html).to include('<p>hi</p>')
      expect(html).not_to include('script')
    end

    it 'does not auto-link by default' do
      html = described_class.process('<p>see http://example.com</p>')

      expect(html).not_to include('<a ')
    end

    it 'auto-links when asked' do
      html = described_class.process('<p>see http://example.com</p>', autolink: true)

      expect(html).to include('<a href="http://example.com"')
    end
  end

  describe '.process with sanitise: false' do
    it 'leaves the HTML alone' do
      html = described_class.process('<script>alert(1)</script>', sanitise: false)

      expect(html).to include('<script>')
    end
  end

  describe '.process with Markdown' do
    it 'converts to HTML' do
      # Commonmarker adds an id and an anchor link to headings by default
      #
      expect(described_class.process('# Hello', engine: markdown)).to match(%r{<h1[^>]*>Hello.*</h1>})
    end

    it 'auto-links' do
      html = described_class.process('See http://example.com', engine: markdown)

      expect(html).to include('<a href="http://example.com"')
    end

    it 'strips scripts' do
      html = described_class.process("<script>alert(1)</script>\n\nhi", engine: markdown)

      expect(html).not_to include('<script')
    end

    it 'gives tables default classes' do
      table = "| A | B |\n|---|---|\n| 1 | 2 |\n"
      html  = described_class.process(table, engine: markdown)

      expect(html).to include('class="listing horizontal bordered striped"')
    end

    it 'applies table class markers and removes the marker' do
      table = "{.bordered .collapsible}\n| A | B |\n|---|---|\n| 1 | 2 |\n"
      html  = described_class.process(table, engine: markdown)

      expect(html).to include('<table class="bordered collapsible">')
      expect(html).not_to include('{.bordered')
      expect(html).not_to include('listing horizontal')
    end

    it 'leaves a stray marker alone' do
      html = described_class.process("{.foo}\n\nJust text", engine: markdown)

      expect(html).to include('{.foo}')
    end

    it 'highlights Rouge-only languages' do
      html = described_class.process("```kotlin\nval x = 1\n```\n", engine: markdown)

      expect(html).to include('rouge source kotlin')
    end

    it 'uses Rouge tags as the fallback fence names' do
      expect(Squeaky::TextFilters::Markdown::ROUGE_LEXERS.keys).to include('armasm', 'bbcbasic', 'kotlin')

      Squeaky::TextFilters::Markdown::ROUGE_LEXERS.each do |name, lexer|
        expect(Rouge::Lexer.find(name)).to eq(lexer)
      end
    end

    it 'has a Rouge lexer class for every fallback language' do
      Squeaky::TextFilters::Markdown::ROUGE_LEXERS.each_value do |lexer|
        expect(lexer).to respond_to(:new)
      end
    end
  end

  describe '.process with Textile' do
    it 'converts to HTML' do
      expect(described_class.process('h1. Hello', engine: textile)).to include('Hello</h1>')
    end

    it 'auto-links' do
      html = described_class.process('See http://example.com', engine: textile)

      expect(html).to include('<a href="http://example.com"')
    end

    it 'does not link twice when Textile already made a link' do
      html = described_class.process('"foo":http://example.com', engine: textile)

      expect(html.scan('<a ').length).to eq(1)
    end
  end

  describe '.process with Textile footnotes' do
    let(:text) { "Some claim[1] and another[2].\n\nfn1. First note.\n\nfn2. Second note." }

    shared_examples 'suffixed footnotes' do
      it 'adds the suffix to both ends of every footnote link' do
        expect(html).to include('id="fnr1XX"')
        expect(html).to include('href="#fn1XX"')
        expect(html).to include('id="fn1XX"')
        expect(html).to include('href="#fnr1XX"')
        expect(html).to include('id="fnr2XX"')
        expect(html).to include('href="#fn2XX"')
        expect(html).to include('id="fn2XX"')
        expect(html).to include('href="#fnr2XX"')
      end
    end

    context 'when sanitising' do
      let(:html) { described_class.process(text, engine: textile, footnote_id_sfx: 'XX') }

      include_examples 'suffixed footnotes'
    end

    context 'without sanitising' do
      let(:html) { described_class.process(text, engine: textile, footnote_id_sfx: 'XX', sanitise: false) }

      include_examples 'suffixed footnotes'
    end

    it 'leaves other ids and hrefs alone' do
      html = described_class.process('"foo":#bar', engine: textile, footnote_id_sfx: 'XX')

      expect(html).to include('href="#bar"')
    end
  end

  describe '.process with Markdown footnotes' do
    let(:text) { "Some claim[^1] and another[^2].\n\n[^1]: First note.\n[^2]: Second note.\n" }

    shared_examples 'suffixed Markdown footnotes' do
      it 'adds the suffix to both ends of every footnote link' do
        expect(html).to include('id="fnref-1XX"')
        expect(html).to include('href="#fn-1XX"')
        expect(html).to include('id="fn-1XX"')
        expect(html).to include('href="#fnref-1XX"')
        expect(html).to include('id="fnref-2XX"')
        expect(html).to include('href="#fn-2XX"')
        expect(html).to include('id="fn-2XX"')
        expect(html).to include('href="#fnref-2XX"')
      end
    end

    context 'when sanitising' do
      let(:html) { described_class.process(text, engine: markdown, footnote_id_sfx: 'XX') }

      include_examples 'suffixed Markdown footnotes'
    end

    context 'without sanitising' do
      let(:html) { described_class.process(text, engine: markdown, footnote_id_sfx: 'XX', sanitise: false) }

      include_examples 'suffixed Markdown footnotes'
    end
  end

  describe '.process with AsciiDoc' do
    it 'converts to HTML' do
      html = described_class.process("== Section\n\nHello *world*.", engine: asciidoc)

      expect(html).to match(%r{<h2[^>]*>Section</h2>})
      expect(html).to include('<strong>world</strong>')
    end

    it 'takes table classes from roles, without adding the default ones' do
      table = "[.bordered.collapsible]\n|===\n| A | B\n\n| 1 | 2\n|===\n"
      html  = described_class.process(table, engine: asciidoc)

      expect(html).to match(/<table[^>]*class="[^"]*bordered[^"]*collapsible/)
      expect(html).not_to include('listing horizontal')
    end

    it 'does not give admonition layout tables the default classes' do
      html = described_class.process("NOTE: Mind the gap.", engine: asciidoc)

      expect(html).to include('admonitionblock')
      expect(html).not_to include('listing horizontal')
    end

    it 'maps Asciidoctor table classes onto ours' do
      table = "[%autowidth,frame=none,stripes=even]\n|===\n| A | B\n\n| 1 | 2\n|===\n"
      html  = described_class.process(table, engine: asciidoc)
      tag   = html[/<table[^>]*>/]

      expect(tag).to include('borderless', 'striped', 'listing')
      expect(tag).not_to include('tableblock')
      expect(tag).not_to include('frame-none')
      expect(tag).not_to include('stripes-even')
      expect(tag).not_to include('fit-content')
    end

    it 'maps the default frame, drops stretch and leaves other classes alone' do
      table = "[.mine]\n|===\n| A | B\n\n| 1 | 2\n|===\n"
      tag   = described_class.process(table, engine: asciidoc)[/<table[^>]*>/]

      expect(tag).to include('bordered', 'grid-all', 'mine')
      expect(tag).not_to include('stretch')
      expect(tag).not_to include('frame-all')
    end

    it 'leaves class-less admonition tables alone' do
      html = described_class.process('NOTE: Mind the gap.', engine: asciidoc)

      expect(html[/<table[^>]*>/]).to eq('<table>')
    end

    it 'highlights source blocks, remapping the Rouge classes' do
      html = described_class.process("[source,ruby]\n----\ndef foo; end\n----\n", engine: asciidoc)

      expect(html).to include('<pre class="rouge highlight')
      expect(html).to include('keyword control')
    end

    it 'wraps highlighted code in a rouge source span with the language class' do
      html = described_class.process("[source,ruby]\n----\ndef foo; end\n----\n", engine: asciidoc)

      expect(html).to include('<pre class="rouge highlight"><code data-lang="ruby"><span class="rouge source ruby">')
      expect(html).to include('keyword control')
    end

    it 'leaves unhighlighted listing blocks without a rouge source wrapper' do
      html = described_class.process("----\ndef foo; end\n----\n", engine: asciidoc)

      expect(html).not_to include('rouge source')
    end

    it 'does not process include directives' do
      html = described_class.process("include::/etc/passwd[]\n", engine: asciidoc)

      expect(html).not_to include('root:')
    end

    it 'sanitises passthrough HTML' do
      html = described_class.process("++++\n<script>alert(1)</script>\n++++\n", engine: asciidoc)

      expect(html).not_to include('<script')
    end

    it 'does not link a URL twice' do
      html = described_class.process('See https://example.com now', engine: asciidoc)

      expect(html.scan('<a ').length).to eq(1)
    end
  end

  describe '.process with AsciiDoc footnotes' do
    let(:text) { "Some claim.footnote:[First note.] And more." }

    shared_examples 'suffixed AsciiDoc footnotes' do
      it 'adds the suffix to both ends of the footnote link' do
        expect(html).to include('id="_footnoteref_1XX"')
        expect(html).to include('href="#_footnotedef_1XX"')
        expect(html).to include('id="_footnotedef_1XX"')
        expect(html).to include('href="#_footnoteref_1XX"')
      end
    end

    it 'adds a suffix to the footnotes container ID when one is provided' do
      html = described_class.process(
        "Some claim.footnote:[First note.]\n",
        engine: asciidoc,
        footnote_id_sfx: 'XX'
      )

      expect(html).to include('id="footnotesXX"')
    end

    context 'when sanitising' do
      let(:html) { described_class.process(text, engine: asciidoc, footnote_id_sfx: 'XX') }

      include_examples 'suffixed AsciiDoc footnotes'
    end

    context 'without sanitising' do
      let(:html) { described_class.process(text, engine: asciidoc, footnote_id_sfx: 'XX', sanitise: false) }

      include_examples 'suffixed AsciiDoc footnotes'
    end
  end

  describe 'argument handling' do
    it 'rejects unknown engines' do
      expect { described_class.process('x', engine: 'bbcode') }.to raise_error(NotImplementedError)
    end
  end

  describe 'wrappers' do
    it '.format is process with an engine' do
      expect(described_class.format('# Hi', engine: markdown))
        .to eq(described_class.process('# Hi', engine: markdown))
    end

    it '.sanitize is process without an engine' do
      expect(described_class.sanitize('<p>x</p><script></script>'))
        .to eq(described_class.process('<p>x</p><script></script>'))
    end
  end

  describe 'helpers' do
    it '.human_name' do
      expectations = {
        Squeaky::MARKUP_ENGINE_TEXTILE  => 'Textile',
        Squeaky::MARKUP_ENGINE_MARKDOWN => 'Markdown',
        Squeaky::MARKUP_ENGINE_ASCIIDOC => 'AsciiDoc',
      }

      # This will fail if the above mapping needs to be updated.
      #
      expect expectations.keys.sort() == Squeaky::MARKUP_ENGINES.sort()

      expectations.each do | engine, result |
        expect(Squeaky.human_name(engine)).to eq(result)
      end

      expectations.each do | engine, result |
        expect(Squeaky.human_name(engine.to_sym)).to eq(result)
      end
    end
  end
end
