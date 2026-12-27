require 'json'

module Dude
  module Transcript
    class RosterFile
      def initialize(path)
        @path = path
      end

      def read
        return {} unless File.exist?(@path)

        data = JSON.parse(File.read(@path))
        data.is_a?(Hash) ? data : {}
      rescue JSON::ParserError, StandardError
        {}
      end
    end
  end
end
