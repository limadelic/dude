require_relative '../../env'
require_relative '../../files'
require_relative '../moves/renamed_row'

module Dude
  module Dudes
    module Sleep
      class Parked
        RenamedRow = Dude::Dudes::Moves::RenamedRow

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

          [names[name], RenamedRow.new(names[name], homes, agents).call(row)]
        end

        def write(data)
          Files.save(@path, data)
        end
      end
    end
  end
end
