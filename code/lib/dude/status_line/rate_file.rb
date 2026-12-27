require 'json'

module Dude
  module StatusLine
    class RateFile
      def initialize(path = File.join(__dir__, 'price_rates.json'))
        @path = path
      end

      def read
        JSON.parse(File.read(@path))
      end
    end
  end
end
