require_relative 'sentence'
require_relative '../filters'

module Dude
  module Grammar
    module Name
      DEFAULT = 'dude'
      KEYWORDS = [*Sentence::FILTERS.select { |_, takes| takes }.keys, *Filters::SETS.words]
      FORK = ' ⑂ '
      SINGLE = /\A(?!(?:#{KEYWORDS.join('|')})\z)[^\s⑂*@-]+\z/

      def self.good?(name)
        !name.empty? && name.split(FORK, -1).all? { |part| SINGLE.match?(part) }
      end
    end
  end
end
