# frozen_string_literal: true

module RuboCop
  module Cop
    module Metz
      # Matches a singleton method whose body is a single pass-through
      # delegation to `new(...).<same_method>(...)` or `self.new(...).<same_method>(...)`,
      # rejecting extra logic in statements or arguments.
      module DelegationWrapper
        SIMPLE_ARG_TYPES = %i[lvar forwarded_args forwarded_restarg forwarded_kwrestarg].freeze
        WRAPPED_ARG_TYPES = %i[splat kwsplat block_pass].freeze

        module_function

        def match?(def_node)
          call = unwrap_parens(def_node.body)
          return false unless call&.send_type? && call.method_name == def_node.method_name

          new_call?(call.receiver) && pass_through_args?(call)
        end

        def unwrap_parens(node)
          node = node.children.first while node&.begin_type? && node.children.one?
          node
        end

        def new_call?(node)
          call = unwrap_parens(node)
          return false unless call&.send_type? && call.method?(:new)

          self_or_implicit_receiver?(call) && pass_through_args?(call)
        end

        def self_or_implicit_receiver?(node)
          node.receiver.nil? || node.receiver.self_type?
        end

        def pass_through_args?(call)
          call.arguments.all? { |arg| pass_through_arg?(arg) }
        end

        def pass_through_arg?(arg)
          node = unwrap_parens(arg)
          return true if SIMPLE_ARG_TYPES.include?(node.type)
          return pass_through_wrapper?(node) if WRAPPED_ARG_TYPES.include?(node.type)

          node.hash_type? && node.children.all? { |child| pass_through_hash_entry?(child) }
        end

        def pass_through_wrapper?(node)
          child = node.children.first
          child.nil? || pass_through_arg?(child)
        end

        def pass_through_hash_entry?(child)
          return pass_through_arg?(child) unless child.pair_type?

          static_hash_key?(child.key) && pass_through_arg?(child.value)
        end

        def static_hash_key?(key)
          key.sym_type? || key.str_type?
        end
      end
    end
  end
end
