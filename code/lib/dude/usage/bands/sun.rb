require_relative 'window'

module Dude
  module Usage
    module Bands
      class Sun < Window
        def initialize(session_data, **parts)
          super(session_data, window: '5h', **parts)
        end
      end
    end
  end
end
