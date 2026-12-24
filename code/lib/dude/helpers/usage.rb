module Dude
  module Helpers
    module Usage
      TEXT = 'Usage: dude FILTERS [COMMAND]'

      def usage
        warn TEXT
        exit 1
      end

      def needs_name(verb)
        abort "failed: #{verb} needs a name"
      end
    end
  end
end
