require_relative 'listener'

module Dude
  module Dudes
    class Roster
      class Parents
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
        end
      end
    end
  end
end
