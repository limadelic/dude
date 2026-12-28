module Dude
  module Dudes
    def self.missing = Claude.missing

    class Claude
      def self.missing = Missing

      class Missing < StandardError
        def initialize(message = 'claude is not on PATH') = super
      end
    end
  end
end
