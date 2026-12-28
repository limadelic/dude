require_relative 'window_band'

module Dude
  module StatusLine
    module Bands
      def self.sun_band = SunBand

      class SunBand < WindowBand
        def initialize(session_data, **parts)
          super(session_data, window: '5h', **parts)
        end
      end
    end
  end
end
