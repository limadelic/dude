require_relative 'window_band'

module Dude
  module StatusLine
    module Bands
      class WeekBand < WindowBand
        def initialize(session_data, **parts)
          super(session_data, window: '7d', **parts)
        end
      end
    end
  end
end
