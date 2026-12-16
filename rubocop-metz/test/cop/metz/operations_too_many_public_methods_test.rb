# frozen_string_literal: true

require_relative "../../test_helper"

class CopMetzOperationsTooManyPublicMethodsTest < Minitest::Test
  include Metz::Test::CopHelper

  SERVICE_PATH = "app/services/checkout.rb"
  OPERATION_PATH = "app/operations/import_accounts.rb"

  def cop_class
    RuboCop::Cop::Metz::OperationsTooManyPublicMethods
  end

  def cop_config
    {
      "MaxPublicMethods" => 1,
      "AllowedMethods" => %w[initialize],
      "Severity" => "refactor"
    }
  end

  def test_cop_is_registered_in_global_registry
    klass = RuboCop::Cop::Registry.global.find_by_cop_name(
      "Metz/OperationsTooManyPublicMethods"
    )

    assert_equal RuboCop::Cop::Metz::OperationsTooManyPublicMethods, klass
  end

  def test_metadata_dsl_is_populated
    meta = RuboCop::Cop::Metz::OperationsTooManyPublicMethods.metz_metadata

    refute_empty meta[:why_it_matters]
    assert_includes %i[safe unsafe manual], meta[:fix_safety]
    refute_empty meta[:suggested_next_moves]
  end

  def test_default_yaml_carries_required_keys
    yaml = YAML.load_file(File.expand_path("../../../config/default.yml", __dir__))
    entry = yaml.fetch("Metz/OperationsTooManyPublicMethods")

    assert_equal true, entry["Enabled"]
    assert_equal 1, entry["MaxPublicMethods"]
    assert_includes Array(entry["AllowedMethods"]), "initialize"
    assert_equal ["app/operations/**/*.rb"], entry.fetch("Include")
  end

  def test_service_adapter_is_out_of_scope_by_default
    refute cop.relevant_file?(SERVICE_PATH)
    refute_offense("class CheckoutAdapter; def call; end; def refund; end; end", file: SERVICE_PATH)
  end

  # Only a direct wrapper around the same public entry counts once (#152).
  {
    build: "def self.build(...); new(...).build; end; def initialize(...); end; def build; end",
    singleton_block: "class << self; def call; new.call; end; end; def call; end",
    explicit_self: "def self.call(...); self.new(...).call; end; def call; end",
    forwarding: "def self.call(*args, **kwargs, &block); new.call(*args, **kwargs, &block); end; def call(...); end",
    parenthesized_call: "def self.call; (new.call); end; def call; end",
    parenthesized_receiver: "def self.call; ((new).call); end; def call; end",
    anonymous_forwarding: "def self.call(*, **, &); new(*, **).call(&); end; def call(*, **, &); end",
    keyword_shorthand: "def self.call(x:); new(x:).call; end; def call; end",
    split: "def self.call(x, y); new(x).call(y); end; def call(y); end",
    instance_first: "def call; end; def self.call; new.call; end"
  }.each do |form, body|
    define_method("test_counts_#{form}_wrapper_once") do
      refute_offense("class RecentInterviewVarietyContext; #{body}; end", file: OPERATION_PATH)
    end
  end

  def test_anonymous_operation_counts_wrapper_once
    refute_offense("Class.new do; def self.call; new.call; end; def call; end; end", file: OPERATION_PATH)
  end

  {
    extra_entry: ["def self.call; new.call; end; def call; end; def refund; end", ":call, :refund"],
    two_pairs: ["def self.call; new.call; end; def call; end; def self.refund; new.refund; end; def refund; end",
                ":call, :refund"],
    different_name: ["def self.run; new.call; end; def call; end", ":run, :call"],
    private_target: ["def self.call; new.call; end; def self.preview; end; private def call; end", ":call, :preview"],
    missing_target: ["def self.call; new.call; end; def self.preview; end", ":call, :preview"],
    extra_logic: ["def self.call(x); log(x); new(x).call; end; def call; end", nil],
    conditional: ["def self.call; new.call if ready?; end; def call; end", nil],
    other_receiver: ["def self.call; client.call; end; def call; end", nil],
    conditional_call_argument: ["def self.call; new.call(ok ? a : b); end; def call(value); end", nil],
    conditional_constructor_argument: ["def self.call; new(ok ? a : b).call; end; def call; end", nil],
    computed_argument: ["def self.call; new(build_deps).call; end; def call; end", nil],
    computed_keyword: ["def self.call(x); new(x: normalize(x)).call; end; def call; end", nil],
    independent: ["def self.call; :ok; end; def call; :ok; end", nil]
  }.each do |form, (body, names)|
    define_method("test_counts_two_entries_for_#{form}") do
      metz_inspect("class Checkout; #{body}; end", OPERATION_PATH)
      assert_equal 1, @metz_offenses.size
      expected = names ? "2 public methods (#{names})" : "2 public methods"
      assert_includes @metz_offenses.first.message, expected
    end
  end

  {
    foreign_method: "def Other.call; end",
    foreign_block: "class << Other; def call; end; end"
  }.each do |form, definition|
    define_method("test_ignores_#{form}_alongside_public_pair") do
      source = "class Checkout; def self.call; new.call; end; def call; end; #{definition}; end"
      refute_offense(source, file: OPERATION_PATH)
    end

    define_method("test_#{form}_cannot_supply_instance_target") do
      source = "class Checkout; def self.call; new.call; end; def self.preview; end; #{definition}; end"
      metz_inspect(source, OPERATION_PATH)
      assert_equal 1, @metz_offenses.size
      assert_includes @metz_offenses.first.message, "2 public methods (:call, :preview)"
    end
  end

  %i[private protected].each do |visibility|
    define_method("test_#{visibility}_instance_visibility_keeps_singleton_methods_public") do
      metz_inspect(<<~RUBY, OPERATION_PATH)
        class Checkout
          #{visibility}
          def call; end
          def self.call; new.call; end
          def self.preview; end
        end
      RUBY
      assert_equal 1, @metz_offenses.size
      assert_includes @metz_offenses.first.message, "2 public methods (:call, :preview)"
    end
  end

  {
    singleton_block: "class << self; def preview; end; end; private_class_method :preview",
    explicit_receiver: "def self.preview; end; self.private_class_method :preview",
    explicit_inline: "self.private_class_method def self.preview; end",
    singleton_private: "def self.preview; end; class << self; private :preview; end",
    named: "def self.preview; end; private_class_method :preview",
    inline: "private_class_method def self.preview; end"
  }.each do |form, definition|
    define_method("test_ignores_#{form}_private_class_method") do
      source = "class Checkout; def self.call; new.call; end; def call; end; #{definition}; end"
      refute_offense(source, file: OPERATION_PATH)
    end
  end

  def test_ignores_method_on_the_singleton_class_itself
    refute_offense(<<~RUBY, file: OPERATION_PATH)
      class Checkout
        def self.call; new.call; end
        def call; end
        class << self
          def self.preview; end
        end
      end
    RUBY
  end

  def test_public_class_method_exposes_private_singleton_block_method
    metz_inspect(<<~RUBY, OPERATION_PATH)
      class Checkout
        def self.call; new.call; end
        def call; end
        class << self
          private
          def preview; end
        end
        public_class_method :preview
      end
    RUBY
    assert_equal 1, @metz_offenses.size
    assert_includes @metz_offenses.first.message, "2 public methods (:call, :preview)"
  end

  def test_singleton_definition_preserves_private_instance_visibility
    refute_offense(<<~RUBY, file: OPERATION_PATH)
      class Checkout
        def call; end
        private
        def self.call; new.call; end
        def helper; end
      end
    RUBY
  end

  def test_fires_on_two_public_methods_in_app_operations
    source = <<~RUBY
      class Checkout
        def call
        end

        def refund
        end
      end
    RUBY

    metz_inspect(source, OPERATION_PATH)

    assert_equal 1, @metz_offenses.size
    assert_equal "Operation `Checkout` defines 2 public methods (:call, :refund); " \
                 "keep a single public entry (max 1, excluding :initialize).", @metz_offenses.first.message
  end

  def test_fires_on_app_operations_path
    source = <<~RUBY
      class Admin::ImportAccounts
        def call; end
        def preview; end
      end
    RUBY

    metz_inspect(source, OPERATION_PATH)

    assert_equal 1, @metz_offenses.size
    assert_equal "Operation `Admin::ImportAccounts` defines 2 public methods (:call, :preview); " \
                 "keep a single public entry (max 1, excluding :initialize).", @metz_offenses.first.message
  end

  def test_anonymous_operation_has_no_name_in_message
    source = <<~RUBY
      Class.new do
        def call; end
        def preview; end
      end
    RUBY

    metz_inspect(source, OPERATION_PATH)

    assert_equal 1, @metz_offenses.size
    assert_equal "Operation defines 2 public methods (:call, :preview); " \
                 "keep a single public entry (max 1, excluding :initialize).", @metz_offenses.first.message
  end

  def test_silent_with_single_public_call_and_initialize
    source = <<~RUBY
      class Checkout
        def initialize(cart:)
          @cart = cart
        end

        def call
          @cart
        end
      end
    RUBY

    refute_offense(source, file: OPERATION_PATH)
  end

  def test_silent_when_helpers_are_private
    source = <<~RUBY
      class Checkout
        def call
          charge
        end

        private

        def charge
        end

        def notify
        end
      end
    RUBY

    refute_offense(source, file: OPERATION_PATH)
  end

  def test_silent_for_private_def_inline
    source = <<~RUBY
      class Checkout
        def call
        end

        private def charge
        end
      end
    RUBY

    refute_offense(source, file: OPERATION_PATH)
  end

  def test_silent_outside_operation_paths
    source = <<~RUBY
      class Checkout
        def call; end
        def refund; end
      end
    RUBY

    refute_offense(source, file: "app/models/checkout.rb")
  end

  def test_counts_singleton_public_methods
    source = <<~RUBY
      class Checkout
        def self.call
        end

        def self.preview
        end
      end
    RUBY

    metz_inspect(source, OPERATION_PATH)

    assert_equal 1, @metz_offenses.size
    assert_match(/:call/, @metz_offenses.first.message)
    assert_match(/:preview/, @metz_offenses.first.message)
  end

  def test_counts_class_self_block_methods
    source = <<~RUBY
      class Checkout
        class << self
          def call
          end

          def preview
          end
        end
      end
    RUBY

    metz_inspect(source, OPERATION_PATH)

    assert_equal 1, @metz_offenses.size
  end

  def test_relevant_file_honors_replaced_include_config
    config = RuboCop::Config.new(
      "Metz/OperationsTooManyPublicMethods" => cop_config.merge("Include" => ["app/commands/**/*.rb"])
    )
    configured_cop = cop_class.new(config)

    assert configured_cop.relevant_file?("app/commands/charge.rb")
    refute configured_cop.relevant_file?("app/services/checkout.rb")
  end

  def test_relevant_file_honors_merged_include_and_exclude_config
    config = RuboCop::Config.new(
      "Metz/OperationsTooManyPublicMethods" => cop_config.merge(
        "Include" => ["app/services/**/*.rb", "app/operations/**/*.rb", "app/commands/**/*.rb"],
        "Exclude" => ["app/commands/legacy.rb"]
      )
    )
    configured_cop = cop_class.new(config)

    assert configured_cop.relevant_file?("app/commands/charge.rb")
    assert configured_cop.relevant_file?("app/services/checkout.rb")
    refute configured_cop.relevant_file?("app/commands/legacy.rb")
  end
end
