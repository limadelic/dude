module Dude
  module Dudes
    def self.stateless = Claude.stateless

    class Claude
      def self.stateless = NoState

      class NoState < Failed
      end
    end
  end
end
