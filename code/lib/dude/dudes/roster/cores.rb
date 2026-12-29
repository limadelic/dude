require_relative '../../local/locals'

module Dude
  module Dudes
    class Roster
      class Cores
        Locals = Local::Locals

        def initialize(locals = Locals)
          @locals = locals
        end

        def follow(data, group, names)
          before = parents(data[group], names)
          yield
          cores = before | parents(data[group], names)
          cores.each { |core| @locals.new(core, data['dudes']).call }
        end

        private

        def parents(rows, names)
          names.filter_map { |name| rows.dig(name, 'parent') }
        end
      end
    end
  end
end
