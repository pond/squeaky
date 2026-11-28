module Squeaky
  module TextFilters

    # Normalises line endings before any parsing happens. Placed in the
    # text-filter stage so both Markdown and Textile pipelines get it.
    #
    class NormaliseLineEndings < HTMLPipeline::TextFilter
      def call(text, context: {}, result: {})
        text.gsub(/\r\n|\n\r|\r/, "\n")
      end
    end
  end
end
