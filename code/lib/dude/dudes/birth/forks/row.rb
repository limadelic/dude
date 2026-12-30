require_relative '../../roster'

module Dude
  module Dudes
    module Birth
      module Forks
        class Row
          def initialize(name, dude, suffix)
            @name = name
            @dude = dude
            @suffix = suffix
          end

          def hold = Roster.new.add('dudes', @name, row(nil))

          def seat(id) = Roster.new.add('dudes', @name, row(id))

          def drop = Roster.new.drop('dudes', @name)

          private

          def row(id)
            {
              'dom' => @dude.dom, 'parent' => @dude.name, 'fork' => @suffix,
              'id' => id
            }.compact
          end
        end
      end
    end
  end
end
