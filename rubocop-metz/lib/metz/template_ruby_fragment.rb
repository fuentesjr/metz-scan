# frozen_string_literal: true

module Metz
  # Turns one Ruby fragment found in a view template into a RuboCop snippet
  # whose offset points back at the fragment inside the template. An opener
  # (`if cond`, `for item in items`, `form_with(...) do |f|`, `items.map { |i|`)
  # is not valid Ruby on its own, so it is reduced to the expression it
  # evaluates; any other invalid fragment is skipped so partial template code
  # never surfaces `Lint/Syntax`.
  module TemplateRubyFragment
    CONDITION = /\A\s*(?:end\s+)?(?:if|unless|while|until|elsif|case|when)\b\s*(?<expr>.*?)(?:\s+(?:then|do))?\s*\z/m
    LOOP = /\A\s*for\b.+?\bin\b\s*(?<expr>.*?)(?:\s+do)?\s*\z/m
    BLOCK = /\A\s*(?<expr>.*?)\s*(?:\bdo\b|\{)(?:\s*\|[^|]*\|)?\s*\z/m
    OPENERS = [CONDITION, LOOP, BLOCK].freeze
    VALUES = /\A\s*when\b\s*(?<expr>.*?)(?:\s+then)?\s*\z/m
    MAGIC_COMMENT = "# frozen_string_literal: true\n\n"
    # Heads a fragment whose text differs from the template's. Other cops would
    # judge, and autocorrect, code that the template does not contain.
    METZ_ONLY = "# rubocop:disable all\n# rubocop:enable Metz\n"

    module_function

    def snippet(body, body_offset, processed_source, header: "")
      return if body.strip.empty?

      source = parse("#{header}#{body}", processed_source)
      return { offset: body_offset - header.length, processed_source: source } if source.valid_syntax?

      reduced(body, body_offset, processed_source, header.empty? ? MAGIC_COMMENT : header)
    end

    def reduced(body, body_offset, processed_source, header)
      matches = OPENERS.lazy.filter_map { |opener| body.match(opener) }
      matches.filter_map { |match| expression(match, body_offset, processed_source, header) }.first ||
        values(body, body_offset, processed_source)
    end

    def expression(match, body_offset, processed_source, header)
      source = parse("#{header}#{match[:expr]}\n", processed_source)
      offset = body_offset + match.begin(:expr) - header.length
      { offset:, processed_source: source } if source.valid_syntax?
    end

    # `when a, *b` lists values, which parse as an array.
    def values(body, body_offset, processed_source)
      return unless (match = body.match(VALUES))

      source = parse("#{METZ_ONLY}[#{match[:expr]}]\n", processed_source)
      offset = body_offset + match.begin(:expr) - METZ_ONLY.length - 1
      { offset:, processed_source: source } if source.valid_syntax?
    end

    def empty(processed_source)
      { offset: 0, processed_source: parse("", processed_source) }
    end

    # Cops and their correctors read the config and registry off the
    # ProcessedSource, so each fragment carries the template's.
    def parse(body, processed_source)
      ruby_version = processed_source.ruby_version || RUBY_VERSION.to_f
      RuboCop::ProcessedSource.new(body, ruby_version, processed_source.path).tap do |source|
        source.config = processed_source.config
        source.registry = processed_source.registry
      end
    end
  end
end
