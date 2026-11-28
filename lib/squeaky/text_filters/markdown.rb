module Squeaky
  module TextFilters

    # https://github.com/gjtorikian/html-pipeline#textfilters
    #
    # As TextFilters::Textile, but uses GFM with Commonmarker handling most of it,
    # but Rouge used for syntax colouring where Commonmarker has no support. This
    # means 'unsafe' rendering mode, but the Selma filter handles that OK.
    #
    class Markdown < HTMLPipeline::TextFilter

      # * "unsafe: true" means any HTML, including malicious output, is retained.
      #   This is needed so that Rouge's HTML data is preserved. We rely on the
      #   Selma filtering to remove anything nasty.
      #
      # * "tagfilter: true" means that certain tags like <script> will be escaped
      #   by Commonmarker before Selma filters them, via "&lt;" etc. - this makes
      #   it easier for people to discuss that kind of markup without needing to
      #   escape manually and is still harmless for truly malicious cases.
      #
      OPTIONS = {
        render: {
          unsafe: true
        },
        extension: {
          tagfilter:         true,
          autolink:          true,
          table:             true,
          strikethrough:     true,
          footnotes:         true,
          description_lists: true,
          math_code:         true,
          math_dollars:      false
        }
      }.freeze

      PLUGINS = {
        syntax_highlighter: { theme: '' }   # CSS classes, not inline style attributes
      }.freeze

      # Things that Syntect 5.3 (Commonmarker -> Comrak -> Syntect) doesn't seem
      # to support, but Rouge does. The "tag" used on e.g. a "```foo" marker for
      # a block comes from Rouge's lexer classes themselves, so the comments
      # below are correct at time-of-writing but might drift over time.
      #
      ROUGE_LEXERS = [
        Rouge::Lexers::ArmAsm,     # 'armasm'
        Rouge::Lexers::Awk,        # 'awk'
        Rouge::Lexers::BBCBASIC,   # 'bbcbasic'
        Rouge::Lexers::CMHG,       # 'cmhg'
        Rouge::Lexers::Docker,     # 'docker'
        Rouge::Lexers::Elixir,     # 'elixir'
        Rouge::Lexers::Fortran,    # 'fortran'
        Rouge::Lexers::Haml,       # 'haml'
        Rouge::Lexers::Hcl,        # 'hcl'
        Rouge::Lexers::Kotlin,     # 'kotlin'
        Rouge::Lexers::M68k,       # 'm68k'
        Rouge::Lexers::MsgTrans,   # 'msgtrans'
        Rouge::Lexers::Nasm,       # 'nasm'
        Rouge::Lexers::Sed,        # 'sed'
        Rouge::Lexers::Swift,      # 'swift'
        Rouge::Lexers::TOML,       # 'toml'
        Rouge::Lexers::TSX,        # 'tsx'
        Rouge::Lexers::Typescript, # 'typescript'
      ].to_h { |lexer| [lexer.tag, lexer] }.freeze

      ROUGE_LANG_ALTERNATION = Regexp.union(ROUGE_LEXERS.keys).freeze
      ROUGE_FENCE_REGEXP     = Regexp.new(
        "^```(#{ROUGE_LANG_ALTERNATION})[ \\t]*\\n(.*?)^```[ \\t]*$",
        Regexp::MULTILINE
      ).freeze

      def call(text, context: {}, result: {})
        rouge_preprocessed_text = text.gsub(ROUGE_FENCE_REGEXP) do
          lang        = $1
          code        = $2
          lexer_class = ROUGE_LEXERS[lang]
          formatter   = Rouge::Formatters::HTML.new
          html        = formatter.format(lexer_class.new.lex(code))

          # Wrap in <pre><code>, preserving the class for styling.
          #
          "<pre><code><span class=\"rouge source #{lang}\">#{html}</span></code></pre>"
        end

        return Commonmarker.to_html(rouge_preprocessed_text, options: OPTIONS, plugins: PLUGINS)
      end
    end
  end
end
