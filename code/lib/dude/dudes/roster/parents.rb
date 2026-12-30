require_relative '../../local/locals'

module Dude
  module Dudes
    class Roster
      class Parents
        Locals = Local::Locals

        def initialize(locals = Locals)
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
