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
    # Keywords and braces that close or divide a construct opened elsewhere.
    CLOSERS = /\A(?:[\s;]|#.*|(?:end|else|begin|ensure)\b|[})\]])*/
    CLAUSES = { /\Arescue\b/ => "begin", /\Ain\b/ => "case 0" }.freeze
    EXECUTABLE = %i[send csend if_guard unless_guard].freeze
    VALUES = /\A\s*when\b\s*(?<expr>.*?)(?:\s+then)?\s*\z/m

    module_function

    def snippet(body, body_offset, processed_source)
      return if body.strip.empty?

      fragment(body, body_offset, processed_source) || reduced(body, body_offset, processed_source)
    end

    # Whether an unread fragment holds nothing to check: only closers, or a
    # `rescue` or `in` clause without a guard, a body or a method call.
    def structure?(body, processed_source)
      rest = body.sub(CLOSERS, "")
      rest.empty? || inert_clause?(rest, processed_source)
    end

    def inert_clause?(code, processed_source)
      _, opener = CLAUSES.find { |keyword, _| code.match?(keyword) }
      return false unless opener

      clause = parse("#{opener}\n#{code}\nend", processed_source)
      clause.valid_syntax? && clause.ast.each_node(*EXECUTABLE).none? &&
        clause.ast.each_node(:resbody, :in_pattern).all? { |branch| branch.body.nil? }
    end

    def reduced(body, body_offset, processed_source)
      matches = OPENERS.lazy.filter_map { |opener| body.match(opener) }
      matches.filter_map { |match| expression(match, body_offset, processed_source) }.first ||
        values(body, body_offset, processed_source)
    end

    def expression(match, body_offset, processed_source)
      fragment(match[:expr], body_offset + match.begin(:expr), processed_source)
    end

    # `when a, *b` lists values, which parse as an array.
    def values(body, body_offset, processed_source)
      return unless (match = body.match(VALUES))

      fragment("[#{match[:expr]}]", body_offset + match.begin(:expr) - 1, processed_source)
    end

    def fragment(code, code_offset, processed_source)
      source = parse(code, processed_source)
      { offset: code_offset, processed_source: source } if source.valid_syntax?
    end

    def empty(processed_source)
      { offset: 0, processed_source: parse("", processed_source) }
    end

    # Cops read the config and registry off the ProcessedSource, so each
    # fragment carries the template's.
    def parse(body, processed_source)
      ruby_version = processed_source.ruby_version || RUBY_VERSION.to_f
      RuboCop::ProcessedSource.new(body, ruby_version, processed_source.path).tap do |source|
        source.config = processed_source.config
        source.registry = processed_source.registry
      end
    end
  end
end
