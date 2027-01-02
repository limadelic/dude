require_relative 'listener'
require_relative '../moves/trash/rows'

module Dude
  module Dudes
    class Roster
      class Parents
        Rows = Dudes::Moves::Trash::Rows

        def initialize(locals = Listener.for(:forks))
          @locals = locals
        end

        def follow(data, group, names)
          before = of(data[group], names)
          yield
          parents = before | of(data[group], names)
          parents.each { |parent| @locals.new(parent, data['dudes']).call }
        end

        private

        def of(rows, names)
          names.filter_map { |name| rows.dig(name, 'parent') }
            .reject { |parent| trashed?(rows, parent) }
        end

        def trashed?(rows, parent)
          !rows.key?(parent) && Rows.new.row(parent)
        end
      end
    end
  end
end
