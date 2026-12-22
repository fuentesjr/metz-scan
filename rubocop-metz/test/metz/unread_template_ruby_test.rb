# frozen_string_literal: true

require_relative "../test_helper"

module Metz
  class UnreadTemplateRubyTest < Minitest::Test
    def test_dividers_that_call_no_methods_hold_nothing_to_check
      assert_empty unread("a.erb", "<% in {name:} %><% in 1...5 %><% end; else %>")
      assert_empty unread("a.erb", "<% rescue A::B, C => e then %><% rescue A; %><% end # comment\n%><% }) %>")
    end

    def test_code_beside_a_divider_is_unread
      tags = ["<% in x if allowed?(x) %>", "<% rescue => e then log(e) %>", "<% rescue => e; log e.a %>",
              "<% else x = 1; if y %>", "<% rescue then yield %>", "<% in x if @enabled %>"]
      assert_equal tags, unread("a.erb", tags.join("\n"))
    end

    def test_haml_attributes_that_are_not_ruby_are_unread_once
      assert_equal ["{ a b => }"], unread("a.haml", "%p{ a b => }\n%p{ a: 1 } \#{ok}")
    end

    def test_slim_reads_unescaped_interpolation_before_giving_up
      assert_equal ["{x = ; 1}}"], unread("a.slim", "p \#{{ok}}\np \#{{x = ; 1}}")
    end

    private

    def unread(path, template)
      extractor = TemplateCopSelection::EXTRACTORS.find { |candidate| candidate.handles?(path) }
      source = RuboCop::ProcessedSource.new(template, 4.0, path)
      extractor.unread_offsets(source).map { |offset| template[offset..].lines(chomp: true).first }
    end
  end
end
