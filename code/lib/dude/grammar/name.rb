require_relative 'sentence'
require_relative '../filters'

module Dude
  module Grammar
    def self.default(...) = Name.default(...)
    def self.name_class = Name
    def self.single(...) = Name.single(...)

    module Name
      def self.default = DEFAULT
      def self.single = SINGLE

      DEFAULT = 'dude'
      TAKES = Sentence::FILTERS.select { |_, takes| takes }.keys
      KEYWORDS = [*TAKES, *Filters::SETS.words]
      FORK = ' ⑂ '
      SINGLE = /\A(?!(?:#{KEYWORDS.join('|')})\z)[^\s⑂*@-]+\z/

      def self.good?(name)
        !name.empty? && name.split(FORK, -1).all? { |part| SINGLE.match?(part) }
      end
    end
  end
end
