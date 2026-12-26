require_relative '../grammar/everybody'
require_relative '../refusal'

module Dude
  module Helpers
    module Usage
      TEXT = 'Usage: dude FILTERS [COMMAND]'

      def usage
        warn TEXT
        exit 1
      end

      def needs_name(verb)
        raise Refusal, "#{verb} needs a name"
      end

      def refuse_everybody(terms)
        raise Refusal, 'that means more than one dude: name one' if Dude::Grammar::Everybody.new(terms).call
      end
    end
  end
end
