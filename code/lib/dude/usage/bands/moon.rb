require_relative 'window'

module Dude
  module Usage
    module Bands
      class Moon < Window
        def initialize(session_data, **parts)
          super(session_data, window: '7d', **parts)
        end
      end
    end
  end
end
