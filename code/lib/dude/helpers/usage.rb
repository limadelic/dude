module Dude
  module Helpers
    module Usage
      TEXT = 'Usage: dude FILTERS [COMMAND]'

      def usage
        warn TEXT
        exit 1
      end
    end
  end
end
