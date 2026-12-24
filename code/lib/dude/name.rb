module Dude
  module Name
    DEFAULT = 'dude'
    WORDS = %w[solo fork dom color core idol don silo new on off rm mv ls]
    FORK = ' ⑂ '
    SINGLE = /\A(?!(?:#{WORDS.join('|')})\z)[^\s⑂*-]+\z/

    def self.good?(name)
      !name.empty? && name.split(FORK, -1).all? { |part| SINGLE.match?(part) }
    end
  end
end
