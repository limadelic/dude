module Dude
  module Helpers
    module Target
      def self.move_target(...) = MoveTarget.new(...)

      MoveTarget = Struct.new(:name, :id, :dom)
    end
  end
end
