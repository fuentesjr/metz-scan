# frozen_string_literal: true

require "minitest/autorun"
require "metz_scan/commands/scan"
require "support/scan_subprocess"

module MetzScan
  module Commands
    class ScanUnreadTemplateNoteTest < Minitest::Test
      include ScanSubprocessSupport

      VIEW = "app/views/a.html.erb"
      TAG = "<% x = 1; if user.account.owner.email %>\n<% end %>\n"
      DASH = "- x = 1; if user.account.owner.email\n"
      FIVE = "app/views/a.html.erb:2, app/views/a.html.erb:11, app/views/b.html.haml:4, " \
             "app/views/c.html.slim:2, app/views/d.html.erb:7"

      %w[text json sarif gh-annotations].each do |format|
        define_method("test_#{format.tr('-', '_')}_notes_one_unread_tag_without_changing_clean_output") do
          with_project(VIEW => "Hello\n") do |dir|
            clean = scan_subprocess(dir, ".", "--format", format)
            assert_equal 0, clean.exitstatus, failure_context(clean)
            assert_empty notes(clean)
            write_project_file(dir, VIEW, TAG)
            result = scan_subprocess(dir, ".", "--format", format)
            assert_equal 0, result.exitstatus, failure_context(result)
            assert_equal clean.stdout, result.stdout
            assert_includes result.stdout, "100% (1/1 files clean)" if format == "text"
            assert_clean_report(result.json) if format == "json"
            assert_note result, "1 place", "#{VIEW}:1"
          end
        end
      end

      def test_all_cops_notes_an_explicit_template
        with_project(VIEW => TAG) do |dir|
          result = scan_subprocess(dir, VIEW, "--all-cops")
          assert_equal 0, result.exitstatus, failure_context(result)
          assert_note result, "1 place", "#{VIEW}:1"
        end
      end

      def test_an_absolute_argument_is_reported_relative_to_the_working_directory
        with_project(VIEW => TAG) do |dir|
          result = scan_subprocess(dir, File.join(dir, VIEW))
          assert_equal 0, result.exitstatus, failure_context(result)
          assert_note result, "1 place", "#{VIEW}:1"
        end
      end

      def test_five_places_are_listed_in_path_and_line_order
        with_project(five_places) do |dir|
          result = scan_subprocess(dir, *five_places.keys)
          assert_equal 0, result.exitstatus, failure_context(result)
          assert_note result, "5 places", FIVE
        end
      end

      def test_only_the_first_five_places_are_listed_even_with_a_finding_elsewhere
        extra = "#{TAG * 3}<%= user.account.owner.email %>"
        with_project(five_places.merge("app/views/e.html.erb" => extra)) do |dir|
          result = scan_subprocess(dir, "app", "--format", "json")
          assert_equal 1, result.exitstatus, failure_context(result)
          assert_equal 1, result.json.dig("summary", "offense_count")
          assert_note result, "8 places", "#{FIVE} and 3 more"
        end
      end

      def test_repeated_scans_report_the_opening_line_with_windows_line_endings
        with_project(VIEW => "Hello\r\n<% x = 1;\r\n if user.account.owner.email %>\r\n<% end %>\r\n") do |dir|
          with_scan_env(nil) do |env|
            runs = Array.new(2) { Result.new(*Open3.capture3(env, *scan_command(["."]), chdir: dir)) }
            runs.each do |run|
              assert_equal 0, run.exitstatus, failure_context(run)
              assert_note run, "1 place", "#{VIEW}:2"
            end
          end
        end
      end

      def test_structural_tags_comments_and_readable_openers_need_no_note
        erb = <<~ERB
          <% if x %><% elsif x %><% else %><% end %>
          <% items.each do |i| %><% end %><% when a, b %>
          <% } %><% end) %><% begin %><% rescue %><% ensure %><% end %>
          <% rescue StandardError => e %><% # if x %>
          <%# x = 1; if user.account.owner.email %><% %>
        ERB
        nested = <<~TEMPLATE
          - if x
            - items.each do |i|
              = i
          - else
            = fallback
        TEMPLATE
        with_project(VIEW => erb, "app/views/b.haml" => nested, "app/views/c.slim" => nested) do |dir|
          assert_clean_without_note(dir, 3)
        end
      end

      def test_directory_scans_ignore_excluded_and_out_of_scope_templates
        with_project(VIEW => TAG, "other/b.html.erb" => TAG, "app/views/c.html.erb" => "Hello",
                     ".rubocop.yml" => "AllCops:\n  Exclude:\n    - '#{VIEW}'\n") do |dir|
          assert_clean_without_note(dir, 1)
        end
      end

      def test_a_template_deleted_after_it_was_checked_does_not_fail_the_scan
        stderr = StringIO.new
        Scan::Runner.require_metz_plugin
        report = { "files" => [{ "path" => "app/views/deleted.html.erb" }] }
        Scan::UnreadTemplateNote.print_note(report, RuboCop::ConfigStore.new, stderr)
        assert_empty stderr.string
      end

      private

      def assert_clean_report(report)
        assert_equal %w[files guidance metadata summary suppressions], report.keys.sort
        assert_equal %w[offenses path], report.fetch("files").first.keys.sort
        keys = %w[clean_file_count files_with_offenses inspected_file_count offense_count offenses_by_cop
                  target_file_count]
        assert_equal keys, report.fetch("summary").keys.sort
        assert_equal 1, report.dig("summary", "clean_file_count")
      end

      def five_places
        { "app/views/d.html.erb" => ("\n" * 6) + TAG, "app/views/c.html.slim" => "\n#{DASH}",
          "app/views/b.html.haml" => "\n\n\n#{DASH}", VIEW => "\n#{TAG}" + ("\n" * 7) + TAG }
      end

      def notes(result)
        result.stderr.lines.grep(/could not read the Ruby/)
      end

      def assert_note(result, count, locations)
        expected = "metz-scan: note: could not read the Ruby at #{count} in view templates, " \
                   "so it was not checked: #{locations}. Put each statement in its own tag or on its own line " \
                   "to have it checked.\n"
        assert_equal [expected], notes(result)
      end

      def assert_clean_without_note(dir, count)
        result = scan_subprocess(dir, ".", "--format", "json")
        assert_equal 0, result.exitstatus, failure_context(result)
        assert_equal count, result.json.dig("summary", "inspected_file_count")
        assert_empty notes(result)
      end
    end
  end
end
