require 'json'

module Dude
  module Transcript
    class RosterFile
      def initialize(path)
        @path = path
      end

      def read
        return {} unless File.exist?(@path)

        JSON.load_file(@path)
      rescue JSON::ParserError, StandardError
        {}
      end
    end
  end
end
