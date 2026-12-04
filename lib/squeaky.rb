require 'html_pipeline'
require 'selma'
require 'rouge'
require 'action_view'
require 'rails_autolink/helpers' # ('rails_autolink' alone only adds a Railtie; no 'auto_link' without a booted app)

require 'redcloth'
require 'commonmarker'
require 'asciidoctor'

require_relative 'squeaky/version'
require_relative 'squeaky/custom_selma_sanitizer_config'

require_relative 'squeaky/convert_filters/passthrough'

require_relative 'squeaky/text_filters/normalise_line_endings'
require_relative 'squeaky/text_filters/textile'
require_relative 'squeaky/text_filters/markdown'
require_relative 'squeaky/text_filters/ascii_doc'
require_relative 'squeaky/text_filters/table_class_marker'
require_relative 'squeaky/text_filters/auto_link'

require_relative 'squeaky/node_filters/ascii_doc_source_wrapper'
require_relative 'squeaky/node_filters/rouge_class_remap'
require_relative 'squeaky/node_filters/table_class'
require_relative 'squeaky/node_filters/footnote'

# Standalone, ActiveRecord-independent pipeline wrapper. Provides:
#
#   Squeaky.process(text, engine:, autolink:, ...)
#     -> optionally sanitised HTML, optionally converted from markup and/or
#        auto-linked
#
# ...and two convenience wrappers around it:
#
#   Squeaky.format(text, engine:, ...)
#     -> formatted + auto-linked + sanitised HTML
#
#   Squeaky.sanitize(text, autolink:)
#     -> sanitised HTML only (optionally auto-linked)
#
# All return HTML strings (not html_safe; callers decide).
#
module Squeaky

  # These are usually used as a source-of-truth for a corresponding database
  # enum type, so if adding or changing anything, you might need a migration.
  #
  MARKUP_ENGINE_MARKDOWN = 'markdown'
  MARKUP_ENGINE_TEXTILE  = 'textile'
  MARKUP_ENGINE_ASCIIDOC = 'asciidoc'
  MARKUP_ENGINES = [
    MARKUP_ENGINE_TEXTILE,
    MARKUP_ENGINE_MARKDOWN,
    MARKUP_ENGINE_ASCIIDOC,
  ]

  # Public, ActiveRecord-independent entry point. Builds and runs the pipeline
  # for the given options. Returns the sanitised HTML string.
  #
  # Sanitisation is usually always applied. Everything else is optional:
  #
  #   engine:          nil (default), or a MARKUP_ENGINE_... value. With nil,
  #                    the input is assumed to already be HTML, so no line
  #                    ending normalisation or markup conversion happens.
  #   autolink:        link bare URLs; defaults to true if an engine is given,
  #                    false otherwise. Always runs *after* conversion, as it
  #                    needs HTML.
  #   redcloth_<foo>:  see TextFilters::Textile (textile-only)
  #   footnote_id_sfx: suffix for footnote IDs/names (when an engine is given);
  #                    if omitted, a time-based unique value is generated
  #
  # Very trusted applications (with a known, very trusted user base or which is
  # processing only uneditable 'canned' content) can pass 'sanitise: false' to
  # disable the Selma sanitiser pass completely; THIS IS OBVIOUSLY DANGEROUS.
  #
  # The pipeline's convert filter is a passthrough (HTML Pipeline requires
  # one). All text-level work happens in text filters, in order: line-ending
  # normalisation, markup -> HTML conversion, then auto-linking. Sanitisation
  # and node filters follow.
  #
  #   process(html)                             # sanitise only
  #   process(html, autolink: true)             # sanitise + auto-link
  #   process(text, engine: MARKUP_ENGINE_...)  # convert + auto-link + sanitise
  #
  def self.process(
    text,
    engine:                nil,
    autolink:              !engine.nil?,
    redcloth_options:      [],
    redcloth_to_html_args: [],
    redcloth_flags:        {},
    footnote_id_sfx:       nil,
    sanitise:              true
  )
    text_filters = []
    node_filters = []

    case engine
      when nil
        # Already HTML; nothing to convert.

      when MARKUP_ENGINE_TEXTILE
        text_filters << TextFilters::NormaliseLineEndings.new
        text_filters << TextFilters::Textile.new(
          redcloth_options:      redcloth_options,
          redcloth_to_html_args: redcloth_to_html_args,
          redcloth_flags:        redcloth_flags
        )

      when MARKUP_ENGINE_MARKDOWN
        text_filters << TextFilters::NormaliseLineEndings.new
        text_filters << TextFilters::Markdown.new
        text_filters << TextFilters::TableClassMarker.new

        node_filters << NodeFilters::RougeClassRemap.new
        node_filters << NodeFilters::TableClass.new

      when MARKUP_ENGINE_ASCIIDOC
        text_filters << TextFilters::NormaliseLineEndings.new
        text_filters << TextFilters::AsciiDoc.new

        # * No TableClassMarker - AsciiDoc has native table roles.
        # * No TableClass - Asciidoctor tables always have classes already, and
        #   its admonition blocks are "class-less" layout tables that must not
        #   get the default data-table classes which TableClass would add.
        #
        node_filters << NodeFilters::AsciiDocSourceWrapper.new
        node_filters << NodeFilters::RougeClassRemap.new

      else
        raise NotImplementedError
    end

    # Both Textile and Markdown generate footnote IDs and links.
    #
    unless engine.nil?
      footnote_filter           = NodeFilters::Footnote.new
      footnote_filter.fn_id_sfx = footnote_id_sfx || "#{Time.now.to_i}#{Time.now.usec}0"

      node_filters << footnote_filter
    end

    text_filters << TextFilters::AutoLink.new if autolink

    pipeline = HTMLPipeline.new(
      text_filters:        text_filters,
      convert_filter:      ConvertFilters::Passthrough.new,
      sanitization_config: sanitise ? CustomSelmaSanitizerConfig::CONFIG : nil,
      node_filters:        node_filters
    )

    (pipeline.call(text)[:output] || '')
  end

  # Convenience wrapper - full format (convert + auto-link + sanitise).
  #
  def self.format(text, engine:, **options)
    process(text, engine: engine, **options)
  end

  # Convenience wrapper - sanitise only, optionally with auto-linking. Useful
  # for content that is already HTML and just needs whitelisting.
  #
  def self.sanitize(text, autolink: false)
    process(text, autolink: autolink)
  end

  # Very simple function that returns the human-readable, properly capitalised
  # equivalent of the given engine - a MARKUP_ENGINE_... value expressed as a
  # String or Symbol.
  #
  def self.human_name(engine)
    string_engine = engine.to_s
    case string_engine
      when MARKUP_ENGINE_ASCIIDOC
        return "AsciiDoc"
      else
        return string_engine.capitalize()
    end
  end
end
