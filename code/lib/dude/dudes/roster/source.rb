require 'json'
require_relative '../../files'

module Dude
  module Dudes
    class Roster
      class Source
        def initialize(path)
          @path = path
        end

        def read
          data = JSON.parse(Files.text(@path) || '{}')
          data.is_a?(Hash) ? data : {}
        rescue StandardError
          {}
        end
      end
    end
  end
end
