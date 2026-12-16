# frozen_string_literal: true

require_relative "delegation_wrapper"

module RuboCop
  module Cop
    module Metz
      # Collects public method definitions on a class body (instance, `def self.*`,
      # and `class << self`) in source order, honoring Ruby visibility rules.
      # Deduplicates pass-through class-to-instance delegation wrappers
      # (`def self.foo(...); new(...).foo; end`) when `#foo` is public.
      class PublicApiMethods
        Entry = Struct.new(:node, :singleton, :visibility) do
          def name = node.method_name
        end
        VISIBILITY_MACROS = %i[private protected public].freeze
        CLASS_VISIBILITY_MACROS = { private_class_method: :private, public_class_method: :public }.freeze

        def initialize(class_node, allowed_methods: %i[initialize])
          @class_node = class_node
          @allowed_methods = allowed_methods.map(&:to_sym).freeze
        end

        def names
          entries = public_entries
          instance_names = entries.filter_map { |entry| entry.name unless entry.singleton }
          entries.filter_map { |entry| entry.name unless wrapper?(entry, instance_names) }
        end

        def count = names.size

        private

        attr_reader :class_node, :allowed_methods

        def public_entries
          @entries = []
          walk_scope(class_node, singleton: false)
          @entries.select { |entry| entry.visibility == :public && !allowed_methods.include?(entry.name) }
        end

        def wrapper?(entry, instance_names)
          entry.singleton && instance_names.include?(entry.name) && DelegationWrapper.match?(entry.node)
        end

        def walk_scope(scope_node, singleton:)
          visibility = :public
          direct_children(scope_node).each do |child|
            visibility = process_node(child, visibility, singleton: singleton)
          end
        end

        def process_node(node, visibility, singleton:)
          return record(node, singleton, visibility) if node.def_type?
          return record_singleton(node, visibility) if !singleton && self_singleton_def?(node)
          return walk_sclass(node, visibility) if !singleton && self_sclass?(node)

          process_visibility(node, visibility, singleton: singleton)
        end

        def record(node, singleton, visibility)
          @entries << Entry.new(node, singleton, visibility)
          visibility
        end

        def record_singleton(node, visibility)
          @entries << Entry.new(node, true, :public)
          visibility
        end

        def walk_sclass(node, visibility)
          walk_scope(node, singleton: true)
          visibility
        end

        def process_visibility(node, visibility, singleton:)
          return visibility unless self_send?(node)
          return apply_scope_visibility(node, visibility, singleton) if scope_visibility?(node)
          return apply_class_visibility(node, visibility) if !singleton && class_visibility?(node)

          visibility
        end

        def apply_scope_visibility(node, visibility, singleton)
          return node.method_name if node.arguments.empty?

          apply_args(node.arguments, node.method_name, singleton ? :sclass : :instance)
          visibility
        end

        def apply_class_visibility(node, visibility)
          apply_args(node.arguments, CLASS_VISIBILITY_MACROS.fetch(node.method_name), :class_macro)
          visibility
        end

        def apply_args(args, target_visibility, mode)
          args.each { |arg| apply_arg(arg, target_visibility, mode) }
        end

        def apply_arg(arg, target_visibility, mode)
          return @entries << Entry.new(arg, mode != :instance, target_visibility) if inline_def_match?(arg, mode)
          return apply_args(arg.children, target_visibility, mode) if arg.array_type?

          update_named(arg, target_visibility, mode != :instance)
        end

        def inline_def_match?(arg, mode)
          mode == :class_macro ? self_singleton_def?(arg) : arg.def_type?
        end

        def update_named(arg, target_visibility, singleton)
          return unless arg.sym_type? || arg.str_type?

          matching = @entries.select { |entry| entry.singleton == singleton && entry.name == arg.value.to_sym }
          matching.each { |entry| entry.visibility = target_visibility }
        end

        def scope_visibility?(node) = VISIBILITY_MACROS.include?(node.method_name)

        def class_visibility?(node) = CLASS_VISIBILITY_MACROS.key?(node.method_name)

        def self_send?(node) = node.send_type? && (node.receiver.nil? || node.receiver.self_type?)

        def self_singleton_def?(node) = node.defs_type? && node.receiver.self_type?

        def self_sclass?(node) = node.sclass_type? && node.identifier.self_type?

        def direct_children(node)
          body = node.body
          return [] unless body

          body.begin_type? ? body.children.compact : [body]
        end
      end
    end
  end
end
