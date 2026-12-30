module Dude
  module Claude
    module Failure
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
