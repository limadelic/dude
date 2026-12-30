module Dude
  module Claude
    class Missing < StandardError
      def initialize(message = 'claude is not on PATH') = super
    end
  end
end
