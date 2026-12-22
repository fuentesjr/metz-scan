# frozen_string_literal: true

require "rubocop"

module MetzScan
  module Commands
    class Scan
      # Template Ruby that does not parse is left out of the scan, so a view can
      # pass without all of it being checked; this names those places once per
      # scan. It reads the templates again because RuboCop's result cache skips
      # the extractors on a repeated scan.
      module UnreadTemplateNote
        LISTED = 5

        module_function

        def print_note(report, config_store, stderr)
          paths = report["files"].map { |file| file["path"] }
          places = paths.flat_map { |path| places_in(path, config_store) }.sort
          stderr.puts(note(places)) unless places.empty?
        end

        def places_in(path, config_store)
          extractor = Metz::TemplateCopSelection::EXTRACTORS.find { |candidate| candidate.handles?(path) }
          return [] unless extractor

          unread_lines(path, extractor, config_store).map { |line| [Runner.display_path(path), line] }
        end

        def unread_lines(path, extractor, config_store)
          source = RuboCop::ProcessedSource.from_file(path, config_store.for_file(path).target_ruby_version)
          extractor.unread_offsets(source).map { |offset| source.buffer.line_for_position(offset) }.uniq
        rescue SystemCallError
          [] # Moved or deleted since RuboCop checked it; the finished report still stands.
        end

        def note(places)
          "metz-scan: note: could not read the Ruby at #{place_count(places.size)} in view templates, " \
            "so it was not checked: #{listed(places)}. " \
            "Put each statement in its own tag or on its own line to have it checked."
        end

        def listed(places)
          names = places.first(LISTED).map { |place| place.join(":") }.join(", ")
          places.size > LISTED ? "#{names} and #{places.size - LISTED} more" : names
        end

        def place_count(count) = count == 1 ? "1 place" : "#{count} places"
      end
    end
  end
end
