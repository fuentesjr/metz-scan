# frozen_string_literal: true

module MetzScan
  module Commands
    class Scan
      class ComplianceScorecard
        RULE_COP_PREFIX = "Metz/"
        SYNTAX_COP_NAME = "Lint/Syntax"
        TOP_FILE_LIMIT = 5

        def self.add_to_summary!(parsed) = new(parsed).add_to_summary!

        def self.record_file_counts!(parsed) = new(parsed).record_file_counts!

        def initialize(parsed)
          @parsed = parsed
        end

        def record_file_counts!
          writable_summary["clean_file_count"] = computed_clean_file_count
          writable_summary["files_with_offenses"] = unclean_file_count
          parsed
        end

        def add_to_summary!
          record_file_counts! unless writable_summary.key?("clean_file_count")
          writable_summary["offenses_by_cop"] = offenses_by_cop
          parsed
        end

        def lines
          ["Summary", "-------", compliance_line, baseline_line, *offense_summary_lines].compact
        end

        private

        attr_reader :parsed

        def offense_summary_lines
          return [clean_line] if offense_count.zero?

          [offense_total_line, "", "By cop:", *formatted_rows(sorted_cop_counts), "",
           "Most offenses:", *formatted_rows(top_file_counts)]
        end

        def clean_line = summary["baseline"] ? "No new or grown offenses." : "No offenses found."

        def compliance_line
          return "Metz compliance: n/a (no files scanned)" if inspected_file_count.zero?

          "Metz compliance: #{compliance_percentage}% (#{clean_file_count}/#{inspected_file_count} files clean)"
        end

        def baseline_line
          return unless (counts = summary["baseline"])

          "Baseline: #{counts.fetch('new_offense_count')} new, #{counts.fetch('grown_offense_count')} grew, " \
            "#{counts.fetch('pre_existing_offense_count')} pre-existing hidden"
        end

        def compliance_percentage = ((clean_file_count.to_f / inspected_file_count) * 100).round

        def clean_file_count = summary.fetch("clean_file_count") { computed_clean_file_count }.to_i

        def computed_clean_file_count = inspected_file_count - unclean_file_count

        def unclean_file_count = files.count { |file| unclean?(file) }

        def unclean?(file)
          Array(file["offenses"]).any? do |offense|
            cop_name = offense.fetch("cop_name")
            cop_name.start_with?(RULE_COP_PREFIX) || cop_name == SYNTAX_COP_NAME
          end
        end

        def offense_total_line
          "#{count_label(offense_count, 'offense')} across #{count_label(sorted_cop_counts.size, 'cop')}"
        end

        def offense_count = offenses_by_cop.values.sum

        def offenses_by_cop
          @offenses_by_cop ||= sorted_cop_counts.to_h
        end

        def sorted_cop_counts
          @sorted_cop_counts ||= cop_counts.sort_by { |cop_name, count| [-count, cop_name] }
        end

        def cop_counts
          offenses.each_with_object(Hash.new(0)) { |offense, counts| counts[offense.fetch("cop_name")] += 1 }
        end

        def top_file_counts = file_counts.sort_by { |path, count| [-count, path] }.first(TOP_FILE_LIMIT)

        def file_counts
          files.filter_map do |file|
            count = Array(file["offenses"]).size
            [file.fetch("path"), count] if count.positive?
          end
        end

        def formatted_rows(rows)
          width = rows.map { |label, _count| label.length }.max
          rows.map { |label, count| "  #{label.ljust(width)}  #{count}" }
        end

        def count_label(count, noun) = "#{count} #{noun}#{'s' unless count == 1}"

        def offenses
          @offenses ||= files.flat_map { |file| Array(file["offenses"]) }
        end

        def files
          @files ||= Array(parsed["files"])
        end

        def inspected_file_count
          @inspected_file_count ||= summary.fetch("inspected_file_count", files.size).to_i
        end

        def summary
          @summary ||= parsed.fetch("summary", {}) || {}
        end

        def writable_summary
          parsed["summary"] ||= {}
        end
      end
    end
  end
end
