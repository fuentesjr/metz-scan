# frozen_string_literal: true

require "psych"
require "rubocop"

module MetzScan
  module Commands
    class Scan
      # Default scans treat target configuration as data. RuboCop's loader
      # renders ERB before parsing YAML, so this boundary owns both the read
      # and the non-executable parse instead of passing a path to that loader.
      module SafeProjectConfig
        ERB_OPENING = "<%"
        PERMITTED_CLASSES = [Regexp].freeze

        class ExecutableConfigError < RuboCop::Error; end

        module_function

        def load(path)
          Psych.safe_load(read(path), permitted_classes: PERMITTED_CLASSES, aliases: true, filename: path) || {}
        end

        def read(path)
          source = File.read(path, encoding: Encoding::UTF_8)
          return source unless source.include?(ERB_OPENING)

          raise ExecutableConfigError, "ERB is not allowed in default scan configuration: #{path}"
        end
      end
    end
  end
end
