module Dude
  module Dudes
    def self.busy = Claude.busy

    class Claude
      def self.busy = Busy

      class Busy < Named
      end
    end
  end
end
