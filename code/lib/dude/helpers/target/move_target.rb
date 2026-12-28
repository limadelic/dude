module Dude
  def self.target = Helpers.target

  module Helpers
    def self.target = Target

    module Target
      def self.move_target(...) = MoveTarget.new(...)

      MoveTarget = Struct.new(:name, :id, :dom)
    end
  end
end
