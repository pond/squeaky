module Squeaky
  module NodeFilters

    # https://github.com/gjtorikian/html-pipeline#nodefilters
    #
    # Maps the classes Asciidoctor puts on its tables onto the closest
    # equivalents for ROOL's site CSS. Only touches tables with Asciidoctor's
    # "tableblock" class; any other table, including Asciidoctor's class-less
    # admonition layout tables, is left alone.
    #
    # Classes with no entry in CLASS_MAP (e.g. "frame-sides", "frame-ends",
    # "grid-all" and any roles the author gave) are left as they are. Duplicates
    # arising from the mapping, e.g. an author's own "bordered" role beside
    # "frame-all", are removed.
    #
    class AsciiDocTableClass < HTMLPipeline::NodeFilter
      SELECTOR = Selma::Selector.new(match_element: "table.tableblock")

      # Asciidoctor class => our class; nil removes the class.
      #
      CLASS_MAP = {
        'tableblock'    => nil,
        'frame-all'     => 'bordered',
        'frame-none'    => 'borderless',
        'stripes-even'  => 'striped',
        'stripes-odd'   => 'striped',
        'stripes-hover' => 'striped',
        'stripes-all'   => 'striped',
        'stripes-none'  => nil,
        'stretch'       => nil,
        'fit-content'   => 'listing',
      }.freeze

      def selector
        SELECTOR
      end

      def handle_element(element)
        classes = element['class'].split.filter_map { |name| CLASS_MAP.fetch(name, name) }
        element['class'] = classes.uniq.join(' ')
      end
    end
  end
end
