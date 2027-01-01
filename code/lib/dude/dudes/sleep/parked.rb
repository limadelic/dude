require_relative '../../env'
require_relative '../../files'
require_relative '../../local/recap/lock'
require_relative '../moves/renamed_row'

module Dude
  module Dudes
    module Sleep
      class Parked
        RenamedRow = Dude::Dudes::Moves::RenamedRow
        Lock = Local::Recap::Lock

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
          change { |data| data.merge(name => row) }
        end

        def put(name, row)
          change { |data| data.merge(name => row) }
        end

        def delete(name)
          change { |data| data.except(name) }
        end

        def forget(name)
          change { |data| data.except(name) if data.key?(name) }
        end

        def rename(names, homes, agents)
          change do |data|
            renamed_rows(data, names, homes, agents) unless data.empty?
          end
        end

        private

        def change
          Lock.new(Lock.key(@path)).call do
            data = yield(read)
            write(data) if data
          end
        end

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
