require 'json'

module Dude
  module StatusLine
    class RateFile
      PATH = File.join(__dir__, 'price_rates.json')

      def read
        JSON.parse(File.read(PATH))
      end
    end
  end
end
