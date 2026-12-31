# frozen_string_literal: true

module MetzScan
  module Commands
    class Scan
      # Marks a finding from a baseline comparison as new or grown. It leads the
      # message because some messages, such as syntax errors, span several lines.
      module BaselineLabel
        module_function

        def prefix(offense)
          [label(offense), offense[:message]].compact.join(" ")
        end

        def label(offense)
          case offense[:baseline_status]
          when "new" then "[new]"
          when "grew" then grew_label(offense[:baseline_growth])
          end
        end

        # Reports saved by v0.11.0 and earlier have no growth numbers.
        def grew_label(growth)
          growth ? "[grew from #{growth['from']} to #{growth['to']}]" : "[grew]"
        end
      end
    end
  end
end
