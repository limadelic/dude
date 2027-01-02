require_relative 'renamed_flags'

module Dude
  module Dudes
    module Moves
      class RenamedRow
        PATH_KEYS = %w[cwd label originCwd].freeze

        def initialize(new, homes, agents)
          @new = new
          @homes = homes
          @agents = agents
        end

        def call(row)
          row = moved_paths(row)
          return row unless row.key?('flags')

          flags = RenamedFlags.new(@new, @homes, @agents).call(row['flags'])
          row.merge('flags' => flags)
        end

        private

        def moved_paths(row)
          paths = row.slice(*PATH_KEYS)
          row.merge(paths.transform_values { |path| moved(path) })
        end

        def moved(path)
          from, to = @homes.find { |home, _| inside?(path, home) }
          from ? to + path.delete_prefix(from) : path
        end

        def inside?(path, home)
          path.is_a?(String) && (path == home || path.start_with?("#{home}/"))
        end
      end
    end
  end
end
