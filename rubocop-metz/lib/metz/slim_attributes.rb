# frozen_string_literal: true

require_relative "template_walker"

module Metz
  # The attributes after a Slim tag: where the Ruby values (`code`) and the
  # quoted values (`quoted`) start and stop, and where the attributes end. Like
  # Slim itself, a Ruby value runs to the first space or closing wrapper outside
  # brackets, and brackets are counted without regard to string literals.
  class SlimAttributes
    WRAPPERS = { "[" => "]", "(" => ")", "{" => "}" }.freeze
    NAME = %r{[^\0\s"'></=\[\](){}]+}
    BRACES = TemplateWalker::BRACES
    QUOTED = /(?<quote>["'])(?>#{BRACES}|(?!\k<quote>)[^{}])*+\k<quote>/
    PARENTHESES = /(?<parentheses>\((?:[^()]|\g<parentheses>)*+\))/
    BRACKETS = /(?<brackets>\[(?:[^\[\]]|\g<brackets>)*+\])/

    attr_reader :code, :quoted, :stop

    def initialize(source, start)
      @source = source
      @stop = start
      @code = []
      @quoted = []
      read
    end

    private

    def read
      wrapper = skip(/\G[ \t]*(?<open>[\[({])/)
      wrapper ? read_wrapped(WRAPPERS.fetch(wrapper[:open])) : read_values(/[ \t]*/, /\s/)
    end

    def skip(pattern)
      match = @source.match(pattern, @stop)
      @stop = match.end(0) if match
      match
    end

    # Wrapped attributes may span lines and may have no value.
    def read_wrapped(close)
      ending = /[\s#{Regexp.escape(close)}]/
      read_values(/\s*/, ending)
      read_values(/\s*/, ending) while skip(/\G\s*#{NAME}(?=#{ending}|\z)/)
      skip(/\G\s*#{Regexp.escape(close)}/)
    end

    def read_values(gap, ending)
      while (match = skip(/\G#{gap}(?:\*(?=\S)|#{NAME}[ \t]*==?[ \t]*(?<value>#{QUOTED})?)/))
        match[:value] ? @quoted << match.offset(:value) : read_code(ending)
      end
    end

    def read_code(ending)
      code = skip(/\G(?>[,\\][ \t]*\n\s*|#{PARENTHESES}|#{BRACKETS}|#{BRACES}|(?!#{ending})[^(\[{])*+/)
      @code << code.offset(0)
    end
  end
end
