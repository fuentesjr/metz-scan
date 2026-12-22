# frozen_string_literal: true

require_relative "template_ruby_extractor"
require_relative "template_walker"

module Metz
  # Ruby extractor for HAML view templates. Mirrors `Metz::ErbRubyExtractor`:
  # registered with `RuboCop::Runner.ruby_extractors` so view-aware Metz cops
  # (currently `Metz/ViewsDeepNavigation`) can run against HAML content.
  #
  # Recognises the HAML constructs that carry Ruby:
  #
  #   * `= expr`, `!= expr`, `&= expr`, `~ expr` - output script, bare or
  #     after an element (`%p= expr`, `.note{ ... }!= expr`)
  #   * `- stmt`             - silent script, including control openers
  #                            (`- if cond`, `- items.each do |item|`)
  #   * `%p{ key: expr }`    - a Ruby attribute hash
  #   * `%p(key=expr)`       - HTML-style attributes, unquoted or interpolated
  #   * `%p[expr]`           - an object reference
  #   * `#{expr}`            - in text, `/` comments, and filter bodies
  #   * `:ruby` filter       - indented block of plain Ruby
  #
  # Script continues over lines that end in `,` or ` |`, and attributes may span
  # lines. `-#` comments and the text nested under them are skipped. Every
  # `.haml` file is extracted; each cop's own scope decides which files it
  # checks. Fragments that are not valid Ruby on their own are skipped, which
  # leaves out the ERB tags in an `:erb` filter.
  module HamlRubyExtractor
    extend TemplateRubyExtractor

    module_function

    def handles?(path)
      File.extname(path.to_s) == ".haml"
    end

    # Reads HAML one line at a time, with each run of ` |` lines joined first.
    class Walker < TemplateWalker
      COMMENT = /\G(?<indent>[ \t]*)-#/
      FILTER = /\G(?<indent>[ \t]*):(?<name>\w+)[ \t]*$/
      SILENT = /\G[ \t]*-[ \t]*/
      ELEMENT = /\G(?:%[\w:-]+|(?=[.#][\w:@-]))[\w:.#@-]*/
      # After a space, `=` is text: `%p = expr`.
      OUTPUT = /\G[<>]*[!&]?[=~](?!=)[ \t]*/
      # `?,` and `?\,` are character literals.
      CONTINUED = /(?<!\W\?)(?<!\?\\),[ \t]*\z/
      QUOTED = /(?<quote>["'])(?>\\.|##{BRACES}|(?!\k<quote>)[^\\])*+\k<quote>/m
      HTML_ATTRIBUTE = /\s*[\w:@#.-]+(?:\s*=\s*(?:#{QUOTED}|(?<code>[^\s"')][^\s)]*)))?/m
      HTML_ATTRIBUTES = /\G\((?>#{HTML_ATTRIBUTE})*+\s*\)/m

      def initialize(processed_source)
        super
        @source = HamlMultiline.join(@source)
      end

      private

      def visit_line
        if (comment = skip(COMMENT)) then skip_block(comment[:indent])
        elsif (filter = skip(FILTER)) then visit_filter(filter)
        elsif skip(SILENT) then add_script(CONTINUED)
        else visit_element
        end
      end

      def visit_filter(filter)
        filter[:name] == "ruby" ? add_ruby_block(filter[:indent]) : add_text(indent: filter[:indent])
      end

      def visit_element
        skip(/\G[ \t]*/)
        visit_attributes if skip(ELEMENT)
        skip(OUTPUT) ? add_script(CONTINUED) : add_text
      end

      def visit_attributes
        nil while visit_ruby_group || visit_html_attributes
        add_unread(@position, @source[@position]) if @source.match?(/\G[{\[]/, @position)
      end

      # The shortest group that parses as Ruby is the whole group.
      def visit_ruby_group
        close = { "{" => "}", "[" => "]" }[@source[@position]]
        stop = @position
        while close && (stop = @source.index(close, stop + 1))
          return @position = stop + 1 if read_ruby_group(@source[@position..stop])
        end
      end

      # HAML passes `{ hash, key: value }` on as method arguments. That is not a
      # Ruby hash, so it is read as an array.
      def read_ruby_group(group)
        [group, "[#{group[1...-1]}]"].any? { |body| read_ruby(@position, body) }
      end

      def visit_html_attributes
        return unless @source.match?(HTML_ATTRIBUTES, @position)

        skip(/\G\(/)
        while (attribute = skip(/\G#{HTML_ATTRIBUTE}/)) do add_html_value(attribute) end
        skip(/\G\s*\)/)
      end

      def add_html_value(attribute)
        return add_ruby(*attribute.offset(:code)) if attribute[:code]

        add_interpolations(*attribute.offset(0))
      end
    end

    # Joins runs of lines ending in ` |` into one line, as HAML does. Blanks
    # replace the pipes and line breaks, so offsets do not move.
    module HamlMultiline
      BLOCK_ARGUMENTS = /do\s*\|\s*[^|]*\s+\|\z/

      module_function

      def join(source)
        lines = source.lines
        lines.zip(lines.drop(1)).map { |line, following| piped?(line) ? unpipe(line, piped?(following)) : line }.join
      end

      def piped?(line)
        text = line.to_s.rstrip
        text.end_with?(" |") && !text.match?(BLOCK_ARGUMENTS)
      end

      def unpipe(line, joined)
        line.sub(/\|\s*\z/) { |tail| joined ? " " * tail.length : tail.tr("|", " ") }
      end
    end
  end
end
