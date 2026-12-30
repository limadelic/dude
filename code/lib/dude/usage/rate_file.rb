require 'json'
require_relative '../files'

module Dude
  module Usage
    class RateFile
      PATH = File.join(__dir__, 'price_rates.json')

      def read
        JSON.parse(Files.read(PATH))
      end
    end
  end
end
