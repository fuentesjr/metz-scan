# frozen_string_literal: true

# Shared Ruby inputs for cop investigations and CLI scans (#153, #154).
module LengthExamples
  METHODS = {
    broadcast: <<~RUBY,
      def broadcast
        Turbo::StreamsChannel.broadcast_replace_to(
          account,
          target: "updates",
          partial: "updates/card",
          locals: {
            account: account,
            user: user,
            title: title,
            status: status,
            date: date
          }
        )
      end
    RUBY
    heredoc: "def text\n  message = <<~TEXT\n#{"    line\n" * 8}  TEXT\n  message\nend\n",
    hash: "def options\n  {\n    a: 1,\n    b: 2,\n    c: 3,\n    d: 4,\n    e: 5\n  }\nend\n",
    array: "def values\n  [\n    1,\n    2,\n    3,\n    4,\n    5\n  ]\nend\n",
    positional: "def publish\n  send_message(\n    a,\n    b,\n    c,\n    d,\n    e\n  )\nend\n",
    statements: "def process\n  a\n  b\n  c\n  d\n  e\n  f\nend\n",
    block: "def process\n  items.each do\n    a\n    b\n    c\n    d\n    e\n    f\n  end\nend\n"
  }.freeze

  ENTRIES = (1..42).map { |i| "    key_#{i}: #{i},\n" }.join.freeze
  CLASSES = {
    constants: "class Catalog\n  GENERAL = {\n#{ENTRIES}  }.freeze\n  CATALOG = {\n#{ENTRIES}  }.freeze\n  " \
               "GROUPS = [\n#{(1..42).map { |i| "    #{i},\n" }.join}  ].freeze\nend\n",
    text: "class Guide\n  TEXT = <<~TEXT\n#{"    line\n" * 105}  TEXT\nend\n",
    behavior: "class Worker\n#{"  value = compute\n" * 102}end\n",
    calls: "class Registry\n#{"  register(\n    first,\n    second\n  )\n" * 26}end\n"
  }.freeze
end
