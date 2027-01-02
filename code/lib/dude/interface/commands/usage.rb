require_relative '../../terminal'
require_relative '../grammar/everybody'
require_relative '../../refusal'

module Dude
  module Interface
    module Commands
      module Usage
        Grammar = Interface::Grammar
        include Grammar

        TEXT = 'Usage: dude FILTERS [COMMAND]'
        MANY = 'that means more than one dude: name one'

        def usage
          Terminal.warn TEXT
          Terminal.exit 1
        end

        def needs_name(verb)
          raise Refusal, "#{verb} needs a name"
        end

        def needs_one(terms)
          return unless Everybody.new(terms).call

          raise Refusal, MANY
        end
      end
    end
  end
end
