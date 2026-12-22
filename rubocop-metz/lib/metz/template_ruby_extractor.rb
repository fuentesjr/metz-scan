# frozen_string_literal: true

require_relative "template_ruby_fragment"

module Metz
  # Shared entry points for the HAML and Slim extractors. Each defines
  # `handles?(path)` and a `Walker` (a `TemplateWalker` subclass) that knows the
  # template language's grammar.
  module TemplateRubyExtractor
    def call(processed_source)
      path = processed_source.path
      return nil unless path && handles?(path)

      snippets = self::Walker.new(processed_source).snippets
      snippets << TemplateRubyFragment.empty(processed_source) if snippets.empty?
      snippets
    end

    # Offsets of the Ruby that `call` leaves out because it cannot be read.
    def unread_offsets(processed_source)
      self::Walker.new(processed_source).unread_offsets
    end

    def install!
      extractors = RuboCop::Runner.ruby_extractors
      entrypoint = method(:call)
      extractors.unshift(entrypoint) unless extractors.include?(entrypoint)
    end
  end
end
