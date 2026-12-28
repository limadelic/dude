require_relative 'value_group'

module Dude
  module Grammar
    class OneValue
      def initialize(rest)
        @rest = rest
      end

      def usage?
        verb, word = @rest
        @rest.size == 2 && ValueGroup.patterns.key?(verb) &&
          !word.match?(ValueGroup.patterns[verb])
      end
    end
  end
end
