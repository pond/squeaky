module Squeaky
  module TextFilters

    # https://github.com/gjtorikian/html-pipeline#textfilters
    #
    # Custom Markdown hack to match occasionally-used Markdown extension found
    # online. Add "{.foo .bar}" on its own line directly above a table to create
    # "<table class='foo bar'>" in generated markup. For example:
    #
    #     {.bordered .collapsible}
    #     | C | D |
    #     |---|---|
    #     | 3 | 4 |
    #
    # Works on the HTML output of TextFilters::Markdown, so must come after it. The
    # marker is a paragraph containing nothing else, immediately followed by a
    # table. The paragraph is dropped and its classes moved to the table. Any
    # other "{...}" text, including inside code (where "<p>" and "<table>" will
    # be escaped), is left alone.
    #
    # Tables given classes this way are skipped by NodeFilters::TableClass, which only
    # adds its default classes to tables with none.
    #
    class TableClassMarker < HTMLPipeline::TextFilter
      # Extended-mode regexp (whitespace and comments are ignored). Group 1
      # captures the class list, e.g. ".foo .bar ".
      #
      MARKER_REGEXP = %r{
        <p>
          \{ :? \s*                # Opening brace, optionally ":" (Kramdown style)
          ( (?: \. [\w-]+ \s* )+ ) # One or more ".class-name" items
          \}                       # Closing brace
        </p>
        \s*                        # Whitespace between paragraph and table
        <table>
      }x

      def call(text, context: {}, result: {})
        text.gsub(MARKER_REGEXP) do
          class_list  = Regexp.last_match(1)     # E.g. ".foo .bar "
          class_names = class_list.scan(/[\w-]+/) # E.g. ["foo", "bar"]

          %(<table class="#{class_names.join(' ')}">)
        end
      end
    end
  end
end
