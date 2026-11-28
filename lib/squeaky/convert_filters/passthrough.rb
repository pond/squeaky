module Squeaky
  module ConvertFilters

    # https://github.com/gjtorikian/html-pipeline#convertfilter
    #
    # Does nothing. HTML Pipeline (3.x) insists on a convert filter when text
    # and/or node filters are present, but all our text->HTML conversion is done
    # via text filters (see e.g. TextFilters::Textile or TextFilters::Markdown).
    #
    class Passthrough < HTMLPipeline::ConvertFilter
      def call(text, context: @context)
        text
      end
    end
  end
end
