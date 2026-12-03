# frozen_string_literal: true

require "minitest/autorun"
require "rubocop"
require "stringio"
require "tmpdir"

require "metz_scan/cli"
require "metz_scan/commands/scan"
require "support/scan_exit_fixtures"
require "support/scan_subprocess"

module MetzScan
  module Commands
    module ScanInProcessSupport
      Status = Struct.new(:exitstatus)

      def scan_subprocess(chdir, *args)
        out = StringIO.new
        err = StringIO.new
        status = run_cli_in_project(chdir, args, out, err)
        ScanSubprocessSupport::Result.new(out.string, err.string, Status.new(status))
      end

      private

      def run_cli_in_project(chdir, args, out, err)
        with_temp_rubocop_cache do
          Dir.chdir(chdir) do
            MetzScan::CLI.start(["scan", *args], stdout: out, stderr: err)
          ensure
            Scan::TargetFileDiscovery.reset_cwd_caches
          end
        end
      end

      def with_temp_rubocop_cache(&)
        Dir.mktmpdir("metz-scan-in-process-cache") do |cache_dir|
          with_rubocop_cache_root(cache_dir, &)
        end
      end

      def with_rubocop_cache_root(cache_dir)
        previous = ENV.fetch("RUBOCOP_CACHE_ROOT", nil)
        ENV["RUBOCOP_CACHE_ROOT"] = cache_dir
        yield
      ensure
        restore_rubocop_cache_root(previous)
      end

      def restore_rubocop_cache_root(previous)
        if previous
          ENV["RUBOCOP_CACHE_ROOT"] = previous
        else
          ENV.delete("RUBOCOP_CACHE_ROOT")
        end
      end
    end

    # R4: a scan that checked no files is a failure to check, not a pass.
    class ScanExitNoFilesTest < Minitest::Test
      include ScanSubprocessSupport
      include ScanInProcessSupport
      include ScanExitFixtures

      def test_default_scan_of_an_empty_directory_exits_2_saying_no_files_scanned
        with_project do |dir|
          assert_exit_2_naming(scan_subprocess(dir, "."), "no files scanned")
        end
      end

      def test_all_cops_scan_of_an_empty_directory_exits_2_saying_no_files_scanned
        with_project do |dir|
          assert_exit_2_naming(scan_subprocess(dir, ".", "--all-cops"), "no files scanned")
        end
      end

      def test_default_scan_exits_2_saying_no_files_scanned_when_the_project_excludes_every_ruby_file
        with_all_files_excluded do |dir|
          assert_exit_2_naming(scan_subprocess(dir, "."), "no files scanned")
        end
      end

      def test_all_cops_scan_exits_2_saying_no_files_scanned_when_the_project_excludes_every_ruby_file
        with_all_files_excluded do |dir|
          assert_exit_2_naming(scan_subprocess(dir, ".", "--all-cops"), "no files scanned")
        end
      end

      private

      def with_all_files_excluded(&)
        with_project("excluded/a.rb" => CLEAN_RUBY, ".rubocop.yml" => EXCLUDE_EVERYTHING_CONFIG, &)
      end
    end

    # Guards for the paths the exit-2 changes must not disturb: a clean scan still exits 0 and
    # a scan that only reports findings still exits 1. These pass before the change by design.
    class ScanExitSuccessPathsTest < Minitest::Test
      include ScanSubprocessSupport
      include ScanInProcessSupport
      include ScanExitFixtures

      # R6: RuboCop prints its pending-cops notice on stderr of clean runs; that notice is not an error.
      def test_a_clean_default_scan_still_exits_zero
        with_project("a.rb" => CLEAN_RUBY) do |dir|
          assert_clean_scan(scan_subprocess(dir, ".", "--format", "json"))
        end
      end

      # R6
      def test_a_clean_all_cops_scan_still_exits_zero
        with_project("a.rb" => CLEAN_RUBY_FOR_STOCK_COPS) do |dir|
          assert_clean_scan(scan_subprocess(dir, ".", "--all-cops", "--format", "json"))
        end
      end

      def test_a_scan_that_only_finds_offenses_still_exits_one
        with_project("many_params.rb" => TOO_MANY_PARAMETERS) do |dir|
          result = scan_subprocess(dir, ".", "--format", "json")

          assert_equal 1, result.exitstatus, failure_context(result)
          assert_equal ["Metz/MethodsTooManyParameters"], result.json.fetch("summary").fetch("offenses_by_cop").keys
        end
      end

      private

      def assert_clean_scan(result)
        assert_equal 0, result.exitstatus, failure_context(result)
        assert_equal 1, result.json.fetch("summary").fetch("inspected_file_count")
      end
    end

    # A rejected project configuration is a RuboCop configuration failure, not a metz-scan crash.
    module ScanConfigFailureAssertions
      private

      def assert_configuration_failure(result, *causes)
        assert_fails_closed(result, *causes)
        assert_includes result.stderr, "RuboCop failed", failure_context(result)
        refute_includes result.stderr, "internal error", failure_context(result)
        refute_includes result.stderr, "undefined method", failure_context(result)
        refute_match(/\.rb:\d+:in /, result.stderr, "expected no Ruby backtrace on stderr\n#{failure_context(result)}")
      end
    end

    # Default scans load project configuration as plain YAML data with RuboCop's
    # own semantics: symbols allowed, duplicate keys warned, malformed or missing
    # configuration rejected as a configuration failure. Runs in a real subprocess
    # so warnings RuboCop writes straight to $stderr are observed.
    class ScanExitDefaultConfigLoadingTest < Minitest::Test
      include ScanSubprocessSupport
      include ScanExitFixtures
      include ScanConfigFailureAssertions

      SYMBOL_VALUE_CONFIG = "Style/StringLiterals:\n  EnforcedStyle: :double_quotes\n"
      NON_HASH_ROOT_CONFIG = "- foo\n"
      DUPLICATE_KEY_CONFIG = "AllCops:\n  SuggestExtensions: false\nAllCops:\n  SuggestExtensions: false\n"
      MISSING_INHERIT_CONFIG = "inherit_from: missing_base.yml\n"

      def test_default_scan_accepts_a_yaml_symbol_value_in_project_config
        with_project(".rubocop.yml" => SYMBOL_VALUE_CONFIG, "a.rb" => CLEAN_RUBY) do |dir|
          result = scan_subprocess(dir, ".")

          assert_equal 0, result.exitstatus, failure_context(result)
        end
      end

      def test_default_scan_rejects_a_config_whose_root_is_not_a_hash
        with_project(".rubocop.yml" => NON_HASH_ROOT_CONFIG, "a.rb" => CLEAN_RUBY) do |dir|
          assert_configuration_failure(scan_subprocess(dir, "."), "Malformed configuration")
        end
      end

      def test_default_scan_warns_about_duplicate_config_keys_and_still_completes
        with_project(".rubocop.yml" => DUPLICATE_KEY_CONFIG, "a.rb" => CLEAN_RUBY) do |dir|
          result = scan_subprocess(dir, ".")

          assert_equal 0, result.exitstatus, failure_context(result)
          assert_includes result.stderr, ".rubocop.yml:1: `AllCops` is concealed by line 3", failure_context(result)
        end
      end

      def test_default_scan_rejects_a_config_that_inherits_from_a_missing_file
        with_project(".rubocop.yml" => MISSING_INHERIT_CONFIG, "a.rb" => CLEAN_RUBY) do |dir|
          result = scan_subprocess(dir, ".")

          assert_configuration_failure(result, "Configuration file not found")
          assert_includes result.stderr, "missing_base.yml", failure_context(result)
        end
      end

      def test_config_loader_skips_bundler_load_when_bundle_gemfile_is_unset
        with_project(".rubocop.yml" => "inherit_gem:\n  missing-test-gem: config.yml\n") do |dir|
          loaded = false
          with_unset_bundle_gemfile do
            stub_bundler_load(-> { loaded = true }) do
              Scan::ProjectConfigScope::ConfigLoader.new.load(File.join(dir, ".rubocop.yml"))
            end
          end

          refute loaded, "expected Bundler.load not to run when BUNDLE_GEMFILE is unset"
        end
      end

      def test_inherited_gem_config_with_erb_names_the_gem_without_asking_user_to_edit_it
        with_project(".rubocop.yml" => "inherit_gem:\n  sample-style: config.yml\n",
                     "gem/config.yml" => "<%= 1 + 1 %>\n") do |dir|
          loader = stub_gem_dir_loader(File.join(dir, "gem"))
          error = assert_raises(Scan::SafeProjectConfig::ExecutableConfigError) do
            loader.load(File.join(dir, ".rubocop.yml"))
          end

          assert_includes error.message, "inherited from gem `sample-style`"
          assert_includes error.message, "--all-cops"
          refute_includes error.message, "Replace ERB with plain YAML"
        end
      end

      private

      def with_unset_bundle_gemfile
        previous = ENV.fetch("BUNDLE_GEMFILE", nil)
        ENV.delete("BUNDLE_GEMFILE")
        yield
      ensure
        previous ? ENV["BUNDLE_GEMFILE"] = previous : ENV.delete("BUNDLE_GEMFILE")
      end

      def stub_bundler_load(callback)
        original = Bundler.method(:load)
        Bundler.define_singleton_method(:load) { callback.call }
        yield
      ensure
        Bundler.define_singleton_method(:load, original) if original
      end

      def stub_gem_dir_loader(gem_dir)
        resolver = Scan::InheritedConfigPaths.new(on_unresolved_gem: ->(*) {}, gem_dir_for: ->(*) { gem_dir })
        Scan::ProjectConfigScope::ConfigLoader.new(path_resolver: resolver)
      end
    end

    # Default scans parse project configuration as data and reject every ERB tag
    # before YAML parsing. `--all-cops` is the explicit trusted-config mode and
    # retains RuboCop's complete configuration behavior.
    class ScanExitErbConfigTest < Minitest::Test
      include ScanSubprocessSupport
      include ScanInProcessSupport
      include ScanExitFixtures
      include ScanConfigFailureAssertions

      ERB_SYNTAX_ERROR_CONFIG = "<% if %>\nAllCops:\n  SuggestExtensions: false\n"
      ERB_RUNTIME_ERROR_CONFIG = "AllCops:\n  TargetRubyVersion: <%= no_such_helper %>\n"
      VALID_CONFIG = "AllCops:\n  SuggestExtensions: false\n"
      SENTINEL = "erb-config-executed"

      CASES = {
        "a_root_config_with_an_erb_syntax_error" =>
          [{ ".rubocop.yml" => ERB_SYNTAX_ERROR_CONFIG, "a.rb" => CLEAN_RUBY }, "syntax"],
        "a_root_config_whose_erb_raises_at_runtime" =>
          [{ ".rubocop.yml" => ERB_RUNTIME_ERROR_CONFIG, "a.rb" => CLEAN_RUBY }, "no_such_helper"],
        "a_nested_config_with_an_erb_syntax_error" =>
          [{ ".rubocop.yml" => VALID_CONFIG, "a.rb" => CLEAN_RUBY, "sub/b.rb" => CLEAN_RUBY,
             "sub/.rubocop.yml" => ERB_SYNTAX_ERROR_CONFIG }, "syntax"],
        "an_inherited_config_whose_erb_raises_at_runtime" =>
          [{ ".rubocop.yml" => "inherit_from: base.yml\n", "base.yml" => ERB_RUNTIME_ERROR_CONFIG,
             "a.rb" => CLEAN_RUBY }, "no_such_helper"]
      }.freeze

      CASES.each do |name, (files, cause)|
        define_method("test_default_scan_exits_2_as_a_configuration_failure_for_#{name}") do
          with_project(files) { |dir| assert_erb_rejection(scan_subprocess(dir, ".")) }
        end

        define_method("test_all_cops_scan_exits_2_as_a_configuration_failure_for_#{name}") do
          with_project(files) { |dir| assert_configuration_failure(scan_subprocess(dir, ".", "--all-cops"), cause) }
        end
      end

      def test_default_scan_rejects_erb_without_executing_it
        with_project("app/a.rb" => CLEAN_RUBY) do |dir|
          sentinel = File.join(dir, SENTINEL)
          File.write(File.join(dir, ".rubocop.yml"), executable_erb_config(sentinel))

          assert_erb_rejection(scan_subprocess(dir, "."))
          refute_path_exists sentinel
        end
      end

      def test_suppression_attribution_rejects_erb_without_executing_it
        with_project do |dir|
          sentinel = File.join(dir, SENTINEL)
          config_path = File.join(dir, ".rubocop.yml")
          File.write(config_path, executable_erb_config(sentinel))

          error = assert_raises(Scan::SafeProjectConfig::ExecutableConfigError) do
            Scan::ExcludeEntryLocator.new(config_path)
          end

          assert_includes error.message, "ERB is not allowed"
          refute_path_exists sentinel
        end
      end

      private

      def executable_erb_config(sentinel_path)
        <<~YAML
          <% File.write(#{sentinel_path.inspect}, "executed") %>
          Metz/MethodsTooLong:
            Exclude:
              - app/**/*
        YAML
      end

      # The rejection tells the user how to proceed: plain YAML, or the trusted --all-cops mode.
      def assert_erb_rejection(result)
        assert_configuration_failure(result, "ERB is not allowed")
        assert_includes result.stderr, "Replace ERB with plain YAML", failure_context(result)
        assert_includes result.stderr, "--all-cops", failure_context(result)
      end
    end

    # Directory scans check view templates (app/views), not every template in the tree.
    # Generator and config templates are not Ruby: reading them as Ruby reports Lint/Syntax
    # noise, and a project holding only such templates has had no code checked.
    # Owner-approved 2026-10-13 with the exit contract.
    class ScanExitTemplatesOutsideViewsTest < Minitest::Test
      include ScanSubprocessSupport
      include ScanInProcessSupport
      include ScanExitFixtures

      VIEW = "app/views/users/show.html.erb"
      SCAFFOLD_FORM = "lib/templates/erb/scaffold/_form.html.erb"
      TEMPLATES_OUTSIDE_VIEWS = {
        "config/nginx.conf.erb" => <<~TEMPLATE,
          server {
            listen <%= ENV.fetch("PORT", 80) %>;
            server_name <%= server_name %>;
            <% if ssl? %>
            ssl_certificate /etc/ssl/<%= server_name %>.crt;
            <% end %>
          }
        TEMPLATE
        "lib/generators/thing/templates/model.rb.erb" => <<~TEMPLATE,
          class <%= class_name %> < ApplicationRecord
          <% attributes.select(&:reference?).each do |attribute| -%>
            belongs_to :<%= attribute.name %>
          <% end -%>
          end
        TEMPLATE
        SCAFFOLD_FORM => <<~TEMPLATE,
          <%%= form_with(model: <%= model_resource_name %>) do |form| %>
            <%% <%= singular_table_name %>.errors.each do |error| %>
              <p><%%= error.full_message %></p>
            <%% end %>
          <%% end %>
        TEMPLATE
        "lib/templates/haml/scaffold/_form.html.haml" => <<~TEMPLATE
          = form_with model: @<%= singular_table_name %> do |form|
            .field
              = form.label :name
        TEMPLATE
      }.freeze

      def test_default_scan_exits_2_saying_no_files_scanned_when_the_only_file_is_a_template_outside_app_views
        with_scaffold_template_only do |dir|
          assert_fails_closed(scan_subprocess(dir, "."), "no files scanned")
        end
      end

      # Already holds: RuboCop's own discovery never sees ERB. Keeps --all-cops unchanged.
      def test_all_cops_scan_still_exits_2_saying_no_files_scanned_when_the_only_file_is_a_template_outside_app_views
        with_scaffold_template_only do |dir|
          assert_fails_closed(scan_subprocess(dir, ".", "--all-cops"), "no files scanned")
        end
      end

      def test_default_directory_scan_exits_0_without_syntax_offenses_when_templates_outside_app_views_are_not_ruby
        with_views_and_other_templates do |dir|
          result = scan_subprocess(dir, ".", "--format", "json")

          assert_equal 0, result.exitstatus, failure_context(result)
          assert_equal [], offense_cop_names(result), failure_context(result)
        end
      end

      def test_default_directory_scan_inspects_the_view_but_none_of_the_templates_outside_app_views
        with_views_and_other_templates do |dir|
          paths = inspected_paths(scan_subprocess(dir, ".", "--format", "json"))

          assert_includes paths, VIEW
          assert_empty paths & TEMPLATES_OUTSIDE_VIEWS.keys
        end
      end

      # Already holds: guards RuboCop's own file discovery staying unchanged.
      def test_all_cops_directory_scan_exits_0_without_syntax_offenses_on_the_same_project
        with_views_and_other_templates do |dir|
          result = scan_subprocess(dir, ".", "--all-cops", "--format", "json")

          assert_equal 0, result.exitstatus, failure_context(result)
          assert_equal [], offense_cop_names(result), failure_context(result)
        end
      end

      private

      def with_scaffold_template_only(&)
        with_project(SCAFFOLD_FORM => TEMPLATES_OUTSIDE_VIEWS.fetch(SCAFFOLD_FORM), &)
      end

      def with_views_and_other_templates(&)
        with_project(TEMPLATES_OUTSIDE_VIEWS.merge("ok.rb" => CLEAN_RUBY, VIEW => CLEAN_ERB_VIEW), &)
      end

      def inspected_paths(result)
        result.json.fetch("files").map { |file| file.fetch("path").delete_prefix("./") }
      end

      def offense_cop_names(result)
        offenses = result.json.fetch("files").flat_map { |file| file.fetch("offenses") }
        offenses.map { |offense| offense.fetch("cop_name") }
      end
    end
  end
end
