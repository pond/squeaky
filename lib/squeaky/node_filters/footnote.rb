module Squeaky
  module NodeFilters

    # https://github.com/gjtorikian/html-pipeline#nodefilters
    #
    # Footnote references and definitions look like this from RedCloth (Textile):
    #
    #     <sup class="footnote" id="fnr1"><a href="#fn1">1</a></sup>
    #     <p class="footnote" id="fn1"><a href="#fnr1"><sup>1</sup></a> ...</p>
    #
    # ...and like this from Commonmarker (Markdown):
    #
    #     <sup class="footnote-ref"><a href="#fn-1" id="fnref-1">1</a></sup>
    #     <li id="fn-1"><p>... <a href="#fnref-1">↩</a></p></li>
    #
    # ...and like this from Asciidoctor (AsciiDoc):
    #
    #     <sup class="footnote">[<a id="_footnoteref_1" class="footnote" href="#_footnotedef_1">1</a>]</sup>
    #     <div class="footnote" id="_footnotedef_1"><a href="#_footnoteref_1">1</a>. ...</div>
    #
    # ...with the Asciidoctor footnotes section wrapped in:
    #
    #     <div id="footnotes">...</div>
    #
    # Appends a suffix to those ids and hrefs so that several pieces of content
    # on one page don't clash. Matches on the id/href values rather than on
    # element names or classes, as the sanitiser may strip "class" before node
    # filters run.
    #
    class Footnote < HTMLPipeline::NodeFilter
      attr_accessor :fn_id_sfx

      # Regex (as a String) of id/href values, without any leading "#", that
      # footnote references, definitions, and the Asciidoctor container use.
      #
      FOOTNOTE_NAMES = [
        'fnr?\d+',                  # Textile:  "fn30", "fnr30"
        'fn(?:ref)?-\d+(?:-\d+)*',  # Markdown: "fn-30", "fnref-30" and "fnref-30-2" for a 2nd reference to a footnote
        '_footnote(?:ref|def)_\d+', # AsciiDoc: "_footnoteref_30", "_footnotedef_30"
        'footnotes',                # AsciiDoc: <div id="footnotes"> container
      ].join('|').freeze

      FOOTNOTE_ID_REGEXP   = /\A(?:#{FOOTNOTE_NAMES})\z/
      FOOTNOTE_HREF_REGEXP = /\A#(?:#{FOOTNOTE_NAMES})\z/
      SELECTOR             = Selma::Selector.new(match_element: "[id], [href]")

      def selector
        SELECTOR
      end

      def handle_element(element)
        id   = element['id']
        href = element['href']

        element['id']   = id   + fn_id_sfx if id   && id.match?(FOOTNOTE_ID_REGEXP)
        element['href'] = href + fn_id_sfx if href && href.match?(FOOTNOTE_HREF_REGEXP)
      end
    end
  end
end
