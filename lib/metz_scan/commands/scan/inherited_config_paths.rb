# frozen_string_literal: true

module MetzScan
  module Commands
    class Scan
      # Resolves `inherit_gem` and local `inherit_from` config paths for
      # ProjectConfigScope, tagging gem-inherited entries with their gem name.
      class InheritedConfigPaths
        def initialize(on_unresolved_gem:, gem_dir_for: nil)
          @on_unresolved_gem = on_unresolved_gem
          @gem_dir_for = gem_dir_for
        end

        def resolve(raw_hash, path)
          gem_entries(raw_hash["inherit_gem"], path) +
            local_paths(raw_hash["inherit_from"], path).map { |inherited_path| [inherited_path, nil] }
        end

        private

        def local_paths(inherit_from, path)
          Array(inherit_from).compact.flat_map { |entry| expand_local_entry(entry, path) }
        end

        def expand_local_entry(entry, path)
          return [] if remote_config?(entry)

          inherited_path = absolute_path?(entry) ? entry : File.expand_path(entry, File.dirname(path))
          glob_path?(inherited_path) ? Dir.glob(inherited_path) : [inherited_path]
        end

        def gem_entries(inherit_gem, path)
          return [] unless inherit_gem.is_a?(Hash)

          inherit_gem.flat_map { |gem_name, config_paths| paths_for_gem(gem_name, config_paths, path) }
        end

        def paths_for_gem(gem_name, config_paths, path)
          gem_dir = find_gem_dir(gem_name, path)
          return [] unless gem_dir

          Array(config_paths).map { |config_path| [File.join(gem_dir, config_path), gem_name] }
        end

        def find_gem_dir(gem_name, path)
          return @gem_dir_for.call(gem_name, path) if @gem_dir_for

          bundled_gem_dir(gem_name) || Gem::Specification.find_by_name(gem_name).gem_dir
        rescue Gem::LoadError
          @on_unresolved_gem.call(path, gem_name)
          nil
        end

        def bundled_gem_dir(gem_name)
          return unless defined?(Bundler)

          bundled_specs[gem_name]&.first&.full_gem_path
        end

        def bundled_specs
          return {} if ENV["BUNDLE_GEMFILE"].to_s.empty?

          Bundler.load.specs
        rescue StandardError
          {}
        end

        def remote_config?(path) = path.to_s.start_with?("http://", "https://")
        def absolute_path?(path) = Pathname.new(path.to_s).absolute?
        def glob_path?(path) = path.match?(/[*?{}\[\]]/)
      end
    end
  end
end
