module Squeaky
  module TextFilters

    # https://github.com/gjtorikian/html-pipeline#textfilters
    #
    # Converts AsciiDoc to HTML via Asciidoctor. As with Textile and Markdown,
    # this is really a text -> HTML step.
    #
    # * "safe: :secure" is Asciidoctor's strictest mode: no "include::"
    #   directives (so no reading local files or URLs), no data-uri embedding.
    #   It does NOT stop raw HTML passthrough ("++++" blocks, "pass:[]"); the
    #   Selma sanitiser deals with those, as it does for raw HTML in Markdown.
    #
    # * Source blocks ("[source,ruby]") are highlighted by Asciidoctor's own
    #   Rouge support, emitting CSS classes as "<pre class='rouge highlight'>"
    #   with Rouge's short token classes. NodeFilters::RougeClassRemap maps
    #   those to the Commonmarker/Syntect-style classes used for Markdown.
    #   Attributes passed through the API cannot be overridden by the document.
    #
    # * Table classes are native: "[.foo.bar]" above a table adds those roles
    #   to its class attribute, so TextFilters::TableClassMarker isn't used,
    #   but Asciidoctor's own special table classes are mapped via
    #   `AsciiDocTableClass`), e.g. `frame-all` becomes `bordered`.
    #
    # * No standalone/header/footer output: converting a String gives just the
    #   document body (and any block containing the footnotes).
    #
    class AsciiDoc < HTMLPipeline::TextFilter
      ATTRIBUTES = {
        'showtitle'          => 'true',   # Allow "= Foo" (H1) top-level output
        'source-highlighter' => 'rouge',
        'rouge-css'          => 'class'   # CSS classes, not inline style attributes
      }.freeze

      def call(text, context: {}, result: {})
        Asciidoctor.convert(text, safe: :secure, attributes: ATTRIBUTES.dup)
      end
    end
  end
end
