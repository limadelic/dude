require 'json'
require_relative '../files'

module Dude
  module Transcript
    class RosterFile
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
