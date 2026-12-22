# frozen_string_literal: true

require_relative "template_ruby_fragment"

module Metz
  # Reads an indentation-driven template (HAML, Slim) from top to bottom and
  # collects the Ruby it holds. Subclasses implement `visit_line`, which reads
  # one construct from `@position` with the helpers below; each `\G` pattern
  # matches at that position. Fragments keep their offset in the template, so
  # offenses point at the template and not at a synthetic snippet.
  #
  # Like the real parsers, the walker ends `#{...}` at the brace that balances
  # it, counting braces only.
  class TemplateWalker
    BRACES = /(?<braces>\{(?:[^{}]|\g<braces>)*+\})/
    INTERPOLATION = /(?<!\\)(?:\\\\)*##{BRACES}/

    def initialize(processed_source)
      @processed_source = processed_source
      # Offsets count from the buffer, where RuboCop has normalized line endings.
      @source = processed_source.buffer.source
      @position = 0
      @snippets = []
      @unread_offsets = []
    end

    def snippets
      read_template
      @snippets
    end

    def unread_offsets
      read_template
      @unread_offsets
    end

    private

    def read_template
      read_line until @position >= @source.length
    end

    # A nested block already ends past its last line break.
    def read_line
      start = @position
      visit_line
      skip(/\G.*\n?/) unless @position > start && @source[@position - 1] == "\n"
    end

    def skip(pattern)
      match = @source.match(pattern, @position)
      @position = match.end(0) if match
      match
    end

    def add_ruby(start, stop, body: @source[start...stop])
      read_ruby(start, body) || add_unread(start, body)
    end

    def add_unread(start, body)
      @unread_offsets << (start + body[/\A\s*/].length) unless structure?(body)
      nil
    end

    def structure?(body) = TemplateRubyFragment.structure?(body, @processed_source)

    def read_ruby(start, body)
      snippet = TemplateRubyFragment.snippet(body, start, @processed_source)
      @snippets << snippet if snippet
      snippet
    end

    # A script runs to the end of its line, and on while the line ends in
    # `continued`.
    def add_script(continued)
      start = @position
      skip(/\G.*/)
      nil while @source[start...@position].match?(continued) && skip(/\G\n.*/)
      add_ruby(start, @position)
    end

    def add_interpolations(start, stop)
      @source[start...stop].to_enum(:scan, INTERPOLATION).each do
        first, last = Regexp.last_match.offset(:braces)
        add_interpolation(start + first + 1, start + last - 1)
      end
    end

    def add_interpolation(start, stop)
      read_interpolation(start, stop) || add_unread(start, @source[start...stop])
    end

    def read_interpolation(start, stop)
      code = @source[start...stop]
      read_ruby(start + code[/\A\s*/].length, code.strip)
    end

    # Text ends with its line, or with its block when `indent` is given.
    def add_text(indent: nil)
      start = @position
      skip(/\G.*/)
      skip_block(indent) if indent
      add_interpolations(start, @position)
    end

    # Skips the rest of the line and the block nested under it.
    def skip_block(indent)
      skip(/\G.*\n?/)
      skip_nested(indent)
    end

    # Skips every line that is blank or indented deeper than `indent`.
    def skip_nested(indent)
      skip(/\G(?:[ \t]*\n|[ \t]{#{indent.length + 1},}.*(?:\n|\z))*/)
    end

    # The Ruby may start on the filter's own line.
    def add_ruby_block(indent)
      inline = !skip(/\G[ \t]*\n/)
      start = @position
      inline ? skip_block(indent) : skip_nested(indent)
      add_ruby(start, @position, body: @processed_source.buffer.source[start...@position])
    end
  end
end
