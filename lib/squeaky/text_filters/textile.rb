module Squeaky
  module TextFilters

    # https://github.com/gjtorikian/html-pipeline#textfilters
    #
    # Runs through RedCloth to convert Textile to HTML. Despite being a "text
    # filter" by base class, this really is a text -> HTML step; the pipeline's
    # convert filter stage is deliberately left unused. Follow this with
    # TextFilters::AutoLink to link anything not converted via Textile
    # '"foo":link' markup.
    #
    class Textile < HTMLPipeline::TextFilter
      # Optional Array of options for RedCloth.new; array of ".to_html" arguments;
      # key-value pairs of accessor writes that are made to the new instance.
      #
      attr_accessor :redcloth_options,
                    :redcloth_to_html_args,
                    :redcloth_flags

      def initialize(redcloth_options: [], redcloth_to_html_args: [], redcloth_flags: {}, **kwargs)
        super(**kwargs)

        @redcloth_options      = redcloth_options
        @redcloth_flags        = redcloth_flags
        @redcloth_to_html_args = redcloth_to_html_args
      end

      def call(text, context: {}, result: {})
        redcloth = RedCloth.new(text, redcloth_options)

        redcloth.filter_html  = redcloth_flags[:filter_html ] if redcloth_flags.key?(:filter_html)
        redcloth.no_span_caps = redcloth_flags[:no_span_caps] if redcloth_flags.key?(:no_span_caps)

        return redcloth.to_html(*redcloth_to_html_args)
      end
    end
  end
end
