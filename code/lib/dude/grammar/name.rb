require_relative 'sentence'
require_relative '../filters'

module Dude
  module Grammar
    module Name
      FILTERS = Sentence::FILTERS

      DEFAULT = 'dude'
      TAKES = FILTERS.select { |_, takes| takes }.keys
      KEYWORDS = [*TAKES, *Filters.sets.words]
      FORK = ' ⑂ '
      SINGLE = /\A(?!(?:#{KEYWORDS.join('|')})\z)[^\s⑂*@-]+\z/

      def self.good?(name)
        !name.empty? && name.split(FORK, -1).all? { |part| SINGLE.match?(part) }
      end
    end
  end
end
