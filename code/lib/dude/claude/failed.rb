module Dude
  module Claude
    class Failed < StandardError
      attr_reader :all

      def initialize(message = nil, all: message)
        super(message)
        @all = all
      end
    end
  end
end
