module Dude
  module Guide
    class Failed < StandardError
      attr_reader :code

      def initialize(text, code = 1)
        @code = code
        super(text)
      end
    end
  end
end
