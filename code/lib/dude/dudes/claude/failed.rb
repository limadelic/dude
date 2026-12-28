module Dude
  module Dudes
    def self.failed = Claude.failed

    class Claude
      def self.failed = Failed

      class Failed < StandardError
        attr_reader :all

        def initialize(message = nil, all: message)
          super(message)
          @all = all
        end
      end
    end
  end
end
