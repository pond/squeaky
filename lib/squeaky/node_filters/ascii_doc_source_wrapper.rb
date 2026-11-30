require "cgi"

module Squeaky
  module NodeFilters

    # Asciidoctor's Rouge integration emits, for "[source,ruby]":
    #
    #   <pre class="rouge highlight"><code data-lang="ruby">…tokens…</code></pre>
    #
    # The Markdown path emits:
    #
    #   <pre><code><span class="rouge source ruby">…tokens…</span></code></pre>
    #
    # ...so that NodeFilters::RougeClassRemap can find the span and remap Rouge's
    # short token classes to the Commonmarker/Syntect-style ones. Rewrite the
    # former into the latter so both engines can share the same structure & CSS.
    #
    class AsciiDocSourceWrapper < HTMLPipeline::NodeFilter
      SELECTOR = Selma::Selector.new(
        match_element: "pre.rouge.highlight > code[data-lang]"
      )

      def selector
        SELECTOR
      end

      def handle_element(element)
        lang = element['data-lang']
        return if lang.nil? || lang.empty?

        # Escape `lang` in case it ever contains special HTML characters
        escaped_lang = CGI.escapeHTML(lang)

        element.prepend(%(<span class="rouge source #{escaped_lang}">), as: :html)
        element.append("</span>", as: :html)
      end
    end
  end
end
