require 'json'

module Dude
  module Transcript
    module LineParser
      def parse_line(line)
        JSON.parse(line.strip) if line.valid_encoding?
      rescue JSON::ParserError
        nil
      end
    end
  end
end
