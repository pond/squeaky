module Squeaky
  module NodeFilters

    # https://github.com/gjtorikian/html-pipeline#nodefilters
    #
    # Match the Rouge wrapper span (our own Rouge fallback for Markdown) or the
    # "<pre class='rouge highlight'>" wrapper (Asciidoctor's built-in Rouge
    # support), then remap descendant token spans so that the classes used
    # *roughly* match things that Commonmarker -> Syntect produces. The existing
    # CSS data then gives 'good enough' highlighting.
    #
    class RougeClassRemap < HTMLPipeline::NodeFilter
      SELECTOR = Selma::Selector.new(
        match_element: "span.rouge.source span[class], pre.rouge.highlight span[class]"
      )

      # Rouge short token class -> Syntect-style scope classes
      #
      ROUGE_TO_SYNTECT = {
        'k'  => 'keyword control',
        'kc' => 'keyword control',
        'kd' => 'keyword control',
        'kn' => 'keyword control',
        'kp' => 'keyword control',
        'kr' => 'keyword control',
        'kt' => 'keyword type',
        'ko' => 'keyword operator',
        'o'  => 'keyword operator',
        'ow' => 'keyword operator',
        'p'  => 'punctuation',
        'pd' => 'punctuation definition',
        'pi' => 'punctuation definition',
        'pb' => 'punctuation definition',
        'py' => 'punctuation definition',
        'n'  => 'variable',
        'na' => 'entity name attribute',
        'nb' => 'support function builtin',
        'nc' => 'entity name class',
        'nf' => 'entity name function',
        'nn' => 'entity name namespace',
        'no' => 'entity name constant',
        'nt' => 'entity name tag',
        'nv' => 'variable other',
        's'  => 'string',
        's1' => 'string quoted single',
        's2' => 'string quoted double',
        'sb' => 'string quoted single',
        'sc' => 'string quoted double',
        'sd' => 'string quoted double',
        'se' => 'string quoted double',
        'sh' => 'string quoted double',
        'si' => 'string quoted double',
        'sr' => 'string regexp',
        'ss' => 'constant other symbol',
        'sx' => 'string other',
        'm'  => 'constant numeric',
        'mb' => 'constant numeric',
        'mf' => 'constant numeric',
        'mh' => 'constant numeric',
        'mi' => 'constant numeric',
        'mo' => 'constant numeric',
        'c'  => 'comment',
        'cm' => 'comment',
        'c1' => 'comment',
        'cs' => 'comment',
        'cp' => 'comment',
        'ch' => 'comment',
        'cpf'=> 'comment'
      }.freeze

      def selector
        SELECTOR
      end

      def handle_element(element)
        klass = element['class']
        return unless klass

        # The "class" attribute is a space-separated list. Rouge puts a single
        # token class on each span (e.g. "kd"), but we split the list anyway, so
        # any other classes on the span survive. Each class with an entry in
        # 'ROUGE_TO_SYNTECT' is replaced (the replacement may itself be several
        # classes, e.g. "keyword control"); all others are left as they are.
        #
        parts = klass.split(/\s+/)
        remapped = parts.map { |p| ROUGE_TO_SYNTECT.fetch(p, p) }

        return if remapped == parts  # (nothing changed - avoid touching the DOM)

        element['class'] = remapped.join(' ')
      end
    end
  end
end
