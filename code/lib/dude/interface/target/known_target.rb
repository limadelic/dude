require_relative '../../dudes/moves/move_target'

module Dude
  module Interface
    module Target
      class KnownTarget
        MoveTarget = Dudes::Moves::MoveTarget
        def initialize(lookup, parentage)
          @lookup = lookup
          @parentage = parentage
        end

        def of(name, row)
          MoveTarget.new(name, @lookup.id(name, row), @parentage.dom(name))
        end
      end
    end
  end
end
