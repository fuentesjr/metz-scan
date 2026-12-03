# frozen_string_literal: true

require "psych"
require "rubocop"

module MetzScan
  module Commands
    class Scan
      # Default scans parse target configuration as plain YAML rather than
      # calling RuboCop's ERB-evaluating loader. Psych.safe_load enforces
      # non-execution; rejecting ERB tags up front ensures ERB configs fail
      # loudly instead of being misparsed as literal YAML.
      module SafeProjectConfig
        ERB_OPENING = "<%"
        PERMITTED_CLASSES = [Regexp, Symbol].freeze

        class ExecutableConfigError < RuboCop::Error; end

        class << self
          def load(path)
            source = read(path)
            check_duplication(source, path)
            validate_hash(parse(source, path), path)
          end

          def read(path)
            source = read_file(path)
            return source unless source.include?(ERB_OPENING)

            raise ExecutableConfigError, erb_error_message(path)
          end

          def gem_erb_error_message(path, gem_name)
            "ERB is not allowed in default scan configuration: #{path} (inherited from gem `#{gem_name}`). " \
              "Run with --all-cops for RuboCop's full trusted-config mode."
          end

          private

          def parse(source, path)
            Psych.safe_load(source, permitted_classes: PERMITTED_CLASSES, aliases: true, filename: path) || {}
          end

          def validate_hash(parsed, path)
            return parsed if parsed.is_a?(Hash)

            raise RuboCop::ValidationError, "Malformed configuration in #{path}"
          end

          def read_file(path)
            File.read(path, encoding: Encoding::UTF_8)
          rescue Errno::ENOENT
            raise RuboCop::ConfigNotFoundError, "Configuration file not found: #{path}"
          end

          def check_duplication(source, path)
            smart_path = RuboCop::PathUtil.smart_path(path)
            RuboCop::YAMLDuplicationChecker.check(source, path) do |key1, key2|
              warn Rainbow(duplication_message(smart_path, key1, key2)).yellow
            end
          end

          def duplication_message(smart_path, key1, key2)
            "#{smart_path}:#{key1.start_line + 1}: `#{key1.value}` is concealed by line #{key2.start_line + 1}"
          end

          def erb_error_message(path)
            "ERB is not allowed in default scan configuration: #{path}. " \
              "Replace ERB with plain YAML, or run with --all-cops for RuboCop's full trusted-config mode."
          end
        end
      end
    end
  end
end
