require_relative '../parentage'
require_relative 'migos'

module Dude
  module Dudes
    class Roster
      class Renamer
        MARK = Parentage::MARK

        def initialize(names, homes)
          @names = names
          @homes = homes
        end

        def call(data)
          data['dudes'] = dudes(data['dudes'])
          Migos.new(data['dudes']).swap(@names)
          data['doms'].each_value { |row| swap(row, 'don', @names) }
        end

        private

        def dudes(rows)
          rows.to_h { |name, row| [@names.fetch(name, name), dude(name, row)] }
        end

        def dude(name, row)
          swap(row, 'parent', @names)
          swap(row, 'home', @homes)
          row['fork'] = fork_of(name) if row.key?('fork') && @names.key?(name)
          row
        end

        def fork_of(name)
          @names[name].split(MARK, 2).last
        end

        def swap(row, key, values)
          row[key] = values[row[key]] if values.key?(row[key])
        end
      end
    end
  end
end
