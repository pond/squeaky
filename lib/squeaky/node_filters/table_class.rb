module Squeaky
  module NodeFilters

    # https://github.com/gjtorikian/html-pipeline#nodefilters
    #
    # Applies a set of default class names to a table that otherwise lacks any.
    #
    class TableClass < HTMLPipeline::NodeFilter
      SELECTOR = Selma::Selector.new(match_element: "table:not([class])")

      def selector
        SELECTOR
      end

      def handle_element(element)
        element["class"] = "listing horizontal bordered striped"
      end
    end
  end
end
