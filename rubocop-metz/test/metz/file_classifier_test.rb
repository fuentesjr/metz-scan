# frozen_string_literal: true

require_relative "../test_helper"

class MetzFileClassifierTest < Minitest::Test
  def test_resolves_to_a_module_not_a_class
    assert_kind_of Module, Metz::FileClassifier
    refute_kind_of Class, Metz::FileClassifier
  end

  def test_responds_to_predicate_api
    %i[controller? view? model? operation?].each do |predicate|
      assert_respond_to Metz::FileClassifier, predicate
    end
  end

  def test_predicates_return_strict_booleans
    boolean_values = [true, false]
    hits = {
      controller?: "app/controllers/x_controller.rb",
      view?: "app/views/x/index.html.erb",
      model?: "app/models/x.rb",
      operation?: "app/operations/x.rb"
    }

    hits.each do |predicate, path|
      hit = Metz::FileClassifier.public_send(predicate, path)
      miss = Metz::FileClassifier.public_send(predicate, "lib/foo.txt")

      assert_includes boolean_values, hit, "#{predicate} returned non-boolean #{hit.inspect}"
      assert_includes boolean_values, miss, "#{predicate} returned non-boolean #{miss.inspect}"
    end
  end

  def test_controller_predicate_matches_only_controllers
    %w[
      app/controllers/users_controller.rb
      app/controllers/admin/users_controller.rb
      app/controllers/api/v1/posts_controller.rb
    ].each do |path|
      assert Metz::FileClassifier.controller?(path), "expected controller? true for #{path}"
    end

    %w[
      lib/foo.rb
      app/models/user.rb
      app/views/users/index.html.erb
      app/controllers/users_controller.txt
      controllers/users_controller.rb
    ].each do |path|
      refute Metz::FileClassifier.controller?(path), "expected controller? false for #{path}"
    end
  end

  def test_view_predicate_matches_only_views_with_template_engine_extensions
    %w[
      app/views/users/index.html.erb
      app/views/users/show.html.haml
      app/views/users/edit.html.slim
      app/views/admin/users/_form.html.erb
    ].each do |path|
      assert Metz::FileClassifier.view?(path), "expected view? true for #{path}"
    end

    %w[
      app/views/users/index.html
      lib/template.erb
      app/controllers/users_controller.rb
      app/views/users/index.html.jbuilder
    ].each do |path|
      refute Metz::FileClassifier.view?(path), "expected view? false for #{path}"
    end
  end

  def test_model_predicate_matches_only_models
    %w[
      app/models/user.rb
      app/models/concerns/searchable.rb
    ].each do |path|
      assert Metz::FileClassifier.model?(path), "expected model? true for #{path}"
    end

    %w[
      app/controllers/users_controller.rb
      app/views/users/index.html.erb
      lib/user.rb
      app/models/user.txt
    ].each do |path|
      refute Metz::FileClassifier.model?(path), "expected model? false for #{path}"
    end
  end

  def test_operation_predicate_matches_only_operations_paths
    %w[
      /project/app/operations/admin/sync.rb
      app/operations/import_accounts.rb
      app/operations/admin/sync.rb
    ].each do |path|
      assert Metz::FileClassifier.operation?(path), "expected operation? true for #{path}"
    end

    %w[
      app/models/user.rb
      app/controllers/users_controller.rb
      app/services/checkout.rb
      app/services/billing/charge.rb
      /project/app/services/billing/charge.rb
      app/operations/checkout.txt
      lib/services/checkout.rb
      app/service/checkout.rb
      app/services/checkout.txt
    ].each do |path|
      refute Metz::FileClassifier.operation?(path), "expected operation? false for #{path}"
    end
  end

  def test_relative_and_absolute_path_consistency_for_controllers
    rel = "app/controllers/x_controller.rb"
    abs = File.expand_path(rel)

    assert_equal Metz::FileClassifier.controller?(rel),
                 Metz::FileClassifier.controller?(abs)
    assert Metz::FileClassifier.controller?(abs),
           "expected absolute controller path to be classified as controller"
  end

  def test_relative_and_absolute_path_consistency_for_views
    rel = "app/views/x/index.html.erb"
    abs = File.expand_path(rel)

    assert_equal Metz::FileClassifier.view?(rel), Metz::FileClassifier.view?(abs)
    assert Metz::FileClassifier.view?(abs),
           "expected absolute view path to be classified as view"
  end

  def test_relative_and_absolute_path_consistency_for_models
    rel = "app/models/user.rb"
    abs = File.expand_path(rel)

    assert_equal Metz::FileClassifier.model?(rel), Metz::FileClassifier.model?(abs)
    assert Metz::FileClassifier.model?(abs),
           "expected absolute model path to be classified as model"
  end

  def test_windows_style_separators_classify_identically_to_posix
    {
      controller?: [
        "app/controllers/users_controller.rb",
        "app/controllers/admin/users_controller.rb"
      ],
      view?: [
        "app/views/users/index.html.erb",
        "app/views/admin/users/_form.html.slim"
      ],
      model?: [
        "app/models/user.rb",
        "app/models/concerns/searchable.rb"
      ]
    }.each do |predicate, posix_paths|
      posix_paths.each do |posix|
        windows = posix.tr("/", "\\")
        relative_windows = windows.sub(/\Aapp/, "app")
        absolute_windows = "C:\\Users\\dev\\project\\#{windows}"

        assert Metz::FileClassifier.public_send(predicate, posix),
               "#{predicate} expected to be true for POSIX #{posix.inspect}"
        assert_equal Metz::FileClassifier.public_send(predicate, posix),
                     Metz::FileClassifier.public_send(predicate, relative_windows),
                     "#{predicate} differs between POSIX #{posix.inspect} " \
                     "and Windows-relative #{relative_windows.inspect}"
        assert_equal Metz::FileClassifier.public_send(predicate, File.expand_path(posix)),
                     Metz::FileClassifier.public_send(predicate, absolute_windows),
                     "#{predicate} differs between POSIX absolute and Windows-absolute for #{posix.inspect}"
      end
    end
  end

  def test_windows_negative_paths_are_consistent_with_posix
    {
      controller?: "lib\\foo.rb",
      view?: "lib\\template.erb",
      model?: "app\\views\\users\\index.html.erb"
    }.each do |predicate, windows_path|
      refute Metz::FileClassifier.public_send(predicate, windows_path),
             "#{predicate} expected false for Windows path #{windows_path.inspect}"
    end
  end

  def test_predicates_are_disjoint_for_canonical_paths
    {
      "app/controllers/users_controller.rb" => :controller?,
      "app/views/users/index.html.erb" => :view?,
      "app/models/user.rb" => :model?
    }.each do |path, expected|
      others = %i[controller? view? model?] - [expected]
      assert Metz::FileClassifier.public_send(expected, path), "#{expected} must be true for #{path}"
      others.each do |predicate|
        refute Metz::FileClassifier.public_send(predicate, path),
               "#{predicate} must be false for #{path}"
      end
    end
  end

  def test_template_predicate_matches_erb_haml_and_slim_anywhere
    %w[
      app/views/users/index.html.erb
      app/components/card.html.erb
      app/components/badge.html.haml
      app/components/modal.html.slim
      lib/template.erb
      C:\project\app\components\card.html.erb
    ].each do |path|
      assert_equal true, Metz::FileClassifier.template?(path), "expected template? true for #{path}"
    end
  end

  def test_template_predicate_rejects_non_template_paths
    [
      "app/models/user.rb",
      "app/components/card.js",
      "app/components/card.css",
      "app/views/users/index.html",
      "app/views/users/index.html.jbuilder",
      "",
      nil
    ].each do |path|
      assert_equal false, Metz::FileClassifier.template?(path), "expected template? false for #{path.inspect}"
    end
  end
end
