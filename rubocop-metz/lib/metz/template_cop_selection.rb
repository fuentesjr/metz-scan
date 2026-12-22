# frozen_string_literal: true

module Metz
  # Lets only Metz cops check view templates. Other cops judge whole Ruby files,
  # so on a template's Ruby they report a missing magic comment or final newline,
  # and their autocorrect breaks the template.
  #
  # RuboCop has no public way to choose cops per file from a plugin, and a
  # `rubocop:disable` comment is not enough: users can re-enable or ignore it.
  # Going by path also covers the language server, which skips our extractors.
  module TemplateCopSelection
    EXTRACTORS = [ErbRubyExtractor, HamlRubyExtractor, SlimRubyExtractor].freeze

    def self.install!
      RuboCop::Cop::Team.prepend(self)
    end

    private

    def roundup_relevant_cops(processed_source)
      cops = super
      return cops if EXTRACTORS.none? { |extractor| extractor.handles?(processed_source.path) }

      cops.select { |cop| cop.class.department == :Metz }
    end
  end
end
