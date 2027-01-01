require_relative 'sentence'
require_relative '../filters'
require_relative '../../dudes/birth/choice'
require_relative '../../dudes/parentage'

module Dude
  module Interface
    module Grammar
      module Name
        MARK = Dudes::Parentage::MARK
        SETS = Filters::SETS
        FILTERS = Sentence::FILTERS

        DEFAULT = Dudes::Birth::Choice::DEFAULT
        TAKES = FILTERS.select { |_, takes| takes }.keys
        KEYWORDS = [*TAKES, *SETS.words]
        SINGLE = /\A(?!(?:#{KEYWORDS.join('|')})\z)[^\s⑂*@-]+\z/

        def self.good?(name)
          !name.empty? &&
            name.split(MARK, -1).all? { |part| SINGLE.match?(part) }
        end
      end
    end
  end
end
