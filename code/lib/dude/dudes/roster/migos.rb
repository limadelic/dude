module Dude
  module Dudes
    class Roster
      class Migos
        def initialize(rows)
          @rows = rows
        end

        def drop(name)
          @rows.delete(name)
          lists.each { |migos| migos.delete(name) }
        end

        def swap(names)
          lists.each { |migos| migos.map! { |migo| names.fetch(migo, migo) } }
        end

        private

        def lists = @rows.values.filter_map { |row| row['migos'] }
      end
    end
  end
end
