# frozen_string_literal: true

require_relative "slim_attributes"
require_relative "template_ruby_extractor"
require_relative "template_walker"

module Metz
  # Ruby extractor for Slim view templates. Mirrors `Metz::ErbRubyExtractor`:
  # registered with `RuboCop::Runner.ruby_extractors` so view-aware Metz cops
  # (currently `Metz/ViewsDeepNavigation`) can run against Slim content.
  #
  # Recognises the Slim constructs that carry Ruby:
  #
  #   * `= expr`, `== expr` - output script, bare or after a tag
  #                           (`p = expr`, `a.link[href=url] == expr`)
  #   * `- stmt`            - control code, including control openers
  #                           (`- if cond`, `- items.each do |item|`)
  #   * `title=expr`        - unquoted attribute values, bare
  #                           (`p title=expr`) or wrapped (`a[href=expr]`)
  #   * `*expr`             - splat attributes
  #   * `#{expr}`           - in quoted attribute values, text, `/!` comments,
  #                           and other filters' bodies
  #   * `ruby:` filter      - plain Ruby, inline or as an indented block
  #
  # Nested tags (`li: a href=expr`) are read like tags on their own line.
  # Script continues over lines that end in `,` or `\`. The lines
  # nested under a `/[if IE]` comment are read as usual; other `/` comments, plain
  # text, and the bodies of filters that Slim does not interpolate
  # (`UNINTERPOLATED`) are skipped. Every `.slim` file is extracted; each cop's
  # own scope decides which files it checks. Fragments that are not valid Ruby
  # on their own are skipped.
  module SlimRubyExtractor
    extend TemplateRubyExtractor

    module_function

    def handles?(path)
      File.extname(path.to_s) == ".slim"
    end

    # Reads Slim one line at a time.
    class Walker < TemplateWalker
      # `/[if IE]` wraps ordinary template lines.
      COMMENT = %r{\G/(?!!|\[.*\][ \t]*$)}
      TEXT = %r{\G(?:[|']|/!)}
      SCRIPT = /\G(?:-|==?[<>']*)[ \t]*/
      OUTPUT = /\G[ \t]*==?[<>']*[ \t]*/
      ENGINES = /asciidoc|markdown|textile|rdoc|coffee|less|sass|scss|javascript|css|ruby/
      FILTER = /\G(?<name>\w+(?=:[ \t]*$)|#{ENGINES}(?=[ \t]*:|[ \t\[({].*=.*:[ \t]*$))/
      UNINTERPOLATED = %w[coffee less sass scss].freeze
      SHORTCUTS = %r{(?:[.#]+(?:[\p{Word}-]|/\d+|:[\w-]+)*)}
      TAG = /\G(?:\p{Word}(?:[\p{Word}:-]*\p{Word})?#{SHORTCUTS}*|#{SHORTCUTS}+|(?=\*\S))[<>']*/
      EXPANSION = /\G[ \t]*:[ \t]*/
      CONTINUED = /[,\\][ \t]*\z/

      private

      def visit_line
        indent = skip(/\G[ \t]*/)[0]
        return skip_block(indent) if skip(COMMENT)
        return add_text(indent:) if skip(TEXT)
        return add_script(CONTINUED) if skip(SCRIPT)

        visit_tag(indent)
      end

      def visit_tag(indent)
        filter = skip(FILTER)
        return visit_filter(filter[:name], indent) if filter
        return add_text unless skip(TAG)

        visit_attributes
        skip(EXPANSION) ? visit_tag(indent) : visit_content(indent)
      end

      def visit_filter(name, indent)
        visit_attributes unless skip(/\G[ \t]*:[ \t]*/)
        return add_ruby_block(indent) if name == "ruby"

        UNINTERPOLATED.include?(name) ? skip_block(indent) : add_text(indent:)
      end

      # Lines nested under a tag's own text are text too.
      def visit_content(indent)
        return add_script(CONTINUED) if skip(OUTPUT)

        add_text(indent:) unless @source.match?(/\G\s*$/, @position)
      end

      def visit_attributes
        attributes = SlimAttributes.new(@source, @position)
        attributes.code.each { |range| add_ruby(*range) }
        attributes.quoted.each { |range| add_interpolations(*range) }
        @position = attributes.stop
      end

      # `#{{expr}}` is Slim's unescaped interpolation.
      def read_interpolation(start, stop)
        super || (@source[start] == "{" && super(start + 1, stop - 1))
      end
    end
  end
end
