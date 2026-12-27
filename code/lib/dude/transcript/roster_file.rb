require 'json'

module Dude
  module Transcript
    class RosterFile
      def initialize(path)
        @path = path
      end

      def read
        data = JSON.parse(File.read(@path))
        data.is_a?(Hash) ? data : {}
      rescue StandardError
        {}
      end
    end
  end
end
