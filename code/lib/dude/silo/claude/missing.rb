module Dude
  module Silo
    class Claude
      class Missing < StandardError
        def initialize(message = 'claude is not on PATH') = super
      end
    end
  end
end
