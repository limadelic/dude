require_relative '../files'

module Dude
  module Usage
    module LineParser
      def parse_line(line)
        Files.data(line.scrub.strip)
      end
    end
  end
end
