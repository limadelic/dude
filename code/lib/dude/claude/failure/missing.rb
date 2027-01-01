module Dude
  module Claude
    module Failure
      class Missing < StandardError
        TEXT = 'claude is not on PATH, install it from ' \
          'https://code.claude.com and open a new terminal'.freeze

        def initialize(message = TEXT) = super
      end
    end
  end
end
