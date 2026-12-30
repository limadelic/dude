require_relative 'value_group'

module Dude
  module Interface
    module Grammar
      class OneValue
        PATTERNS = ValueGroup::PATTERNS

        def initialize(rest)
          @rest = rest
        end

        def usage?
          verb, word = @rest
          @rest.size == 2 && PATTERNS.key?(verb) &&
            !word.match?(PATTERNS[verb])
        end
      end
    end
  end
end
