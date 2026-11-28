module Squeaky
  module TextFilters

    # https://github.com/gjtorikian/html-pipeline#textfilters
    #
    # Auto-links anything not already converted to a link through e.g. Textile
    # '"foo":link' markup or other means.
    #
    # NOTE: This must be placed in the pipeline's text filter list *after* the
    # filter that converts markup to HTML (e.g. TextFilters::Textile), as it works
    # on HTML, not on raw markup source - otherwise it would link URLs inside
    # code fences and break Textile's '"foo":http://...' syntax.
    #
    class AutoLink < HTMLPipeline::TextFilter
      include ActionView::Helpers::TextHelper
      include ActionView::Helpers::UrlHelper

      def call(text, context: {}, result: {})

        # Sanitization is disabled as we use CustomSelmaSanitizerConfig for
        # that via the HTML pipeline; Auto Link's variant is very aggressive.
        #
        html = auto_link(text, sanitize: false) do | link_text |
          truncate(link_text, length: 55, omission: '…')
        end

        return html
      end
    end
  end
end
