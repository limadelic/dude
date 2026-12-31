require_relative '../../env'
require_relative '../../files'
require_relative '../moves/renamed_flags'

module Dude
  module Dudes
    module Sleep
      class Parked
        RenamedFlags = Dude::Dudes::Moves::RenamedFlags
        PATH_KEYS = %w[cwd label originCwd].freeze

        def initialize(path = nil)
          @path = path || File.join(Env.claude, 'dude', 'off.json')
        end

        def read
          Files.json(@path) || {}
        end

        def save(name, id, cwd, flags = nil, keep = {})
          row = {
            'id' => id, 'cwd' => cwd,
            'flags' => flags
          }.merge(keep).compact
          write(read.merge(name => row))
        end

        def put(name, row)
          write(read.merge(name => row))
        end

        def delete(name)
          write(read.except(name))
        end

        def forget(name)
          delete(name) if read.key?(name)
        end

        def rename(names, homes, agents)
          data = Files.json(@path)
          write(renamed_rows(data, names, homes, agents)) if data
        end

        private

        def renamed_rows(data, names, homes, agents)
          data.to_h { |name, row| renamed(name, row, names, homes, agents) }
        end

        def renamed(name, row, names, homes, agents)
          return [name, row] unless names.key?(name)

          [names[name], renamed_row(row, names[name], homes, agents)]
        end

        def renamed_row(row, new, homes, agents)
          row = moved_paths(row, homes)
          return row unless row.key?('flags')

          flags = RenamedFlags.new(new, homes, agents).call(row['flags'])
          row.merge('flags' => flags)
        end

        def moved_paths(row, homes)
          paths = row.slice(*PATH_KEYS)
          row.merge(paths.transform_values { |path| moved(path, homes) })
        end

        def moved(path, homes)
          from, to = homes.find { |home, _| inside?(path, home) }
          from ? to + path.delete_prefix(from) : path
        end

        def inside?(path, home)
          path.is_a?(String) && (path == home || path.start_with?("#{home}/"))
        end

        def write(data)
          Files.save(@path, data)
        end
      end
    end
  end
end
