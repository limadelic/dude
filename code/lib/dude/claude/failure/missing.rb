module Dude
  module Claude
    module Failure
      class Missing < StandardError
        def initialize(message = 'claude is not on PATH') = super
      end
    end
  end
end
