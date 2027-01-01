require_relative '../parentage'
require_relative 'migos'

module Dude
  module Dudes
    class Roster
      class Renamer
        MARK = Parentage::MARK

        def initialize(names, homes, solos)
          @names = names
          @homes = homes
          @solos = solos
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
          return solo(row, @solos[name]) if @solos.key?(name)

          swap(row, 'parent', @names)
          swap(row, 'home', @homes)
          row['fork'] = fork_of(name) if row.key?('fork') && @names.key?(name)
          row
        end

        def solo(row, home)
          row.except('parent', 'fork').merge('type' => 'solo', 'home' => home)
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
