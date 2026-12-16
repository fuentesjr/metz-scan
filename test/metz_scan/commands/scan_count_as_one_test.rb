# frozen_string_literal: true

require "minitest/autorun"
require "support/scan_subprocess"
require_relative "../../../rubocop-metz/test/metz/test/length_examples"

module MetzScan
  module Commands
    class ScanCountAsOneTest < Minitest::Test
      include ScanSubprocessSupport

      def test_explain_method_defaults
        assert_explains("Metz/MethodsTooLong", "array, hash, heredoc, method_call")
      end

      def test_explain_class_defaults
        assert_explains("Metz/ClassesTooLong", "array, hash, heredoc")
      end

      def test_method_defaults_keep_statements_and_blocks
        messages = scan_examples(LengthExamples::METHODS, "Metz/MethodsTooLong")
        assert_includes messages.fetch("statements.rb").join, "[6/5]"
        assert_equal %w[block.rb statements.rb], messages.keys.sort
      end

      def test_class_defaults_keep_behavior_and_positional_calls
        messages = scan_examples(LengthExamples::CLASSES, "Metz/ClassesTooLong")
        assert_includes messages.fetch("behavior.rb").join, "[102/100]"
        assert_equal %w[behavior.rb calls.rb], messages.keys.sort
      end

      def test_empty_method_override
        examples = LengthExamples::METHODS.slice(:hash, :heredoc, :positional)
        messages = scan_examples(examples, "Metz/MethodsTooLong", override: true)
        assert_equal %w[hash.rb heredoc.rb positional.rb], messages.keys.sort
      end

      def test_empty_class_override
        messages = scan_examples(LengthExamples::CLASSES.slice(:constants), "Metz/ClassesTooLong", override: true)
        assert_equal ["constants.rb"], messages.keys
      end

      private

      def assert_explains(cop, values)
        with_project do |dir|
          command = [RbConfig.ruby, File.join(REPO_ROOT, "bin/metz-scan"), "explain", cop]
          stdout, stderr, status = Open3.capture3(base_env(File.join(dir, "cache")), *command, chdir: dir)
          assert_predicate status, :success?, stderr
          assert_includes stdout.lines.map(&:strip), "CountAsOne: #{values}"
        end
      end

      def scan_examples(examples, cop, override: false)
        files = examples.transform_keys { |name| "#{name}.rb" }
        files[".rubocop.yml"] = "#{cop}:\n  CountAsOne: []\n" if override
        with_project(files) do |dir|
          result = scan_subprocess(dir, ".", "--format", "json", *("--all-cops" if override))
          assert_equal 1, result.exitstatus, failure_context(result)
          scanned = result.json.fetch("files")
          assert_equal examples.size, scanned.size
          messages_for_cop(scanned, cop)
        end
      end

      def messages_for_cop(scanned, cop)
        by_path = scanned.to_h do |file|
          offenses = file.fetch("offenses").select { |entry| entry.fetch("cop_name") == cop }
          [File.basename(file.fetch("path")), offenses.map { |entry| entry.fetch("message") }]
        end
        by_path.reject { |_path, messages| messages.empty? }
      end
    end
  end
end
