require 'json'

module Dude
  module Transcript
    class RosterFile
      def initialize(path)
        @path = path
      end

      def read
        return {} unless File.exist?(@path)

        JSON.parse(File.read(@path))
      rescue JSON::ParserError, StandardError
        {}
      end
    end
  end
end
