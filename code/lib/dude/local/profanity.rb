module Dude
  module Local
    class Profanity
      WORDS = [
        'fuck(?:ing|ed)?', 'motherfucker', 'shit(?:ty)?', 'bullshit',
        'cojon(?:es|azos)?', 'repinga', 'pinga', 'puta(?:s)?',
        'mierda', 'mofos?'
      ]
      PATTERN = /\b(?:#{WORDS.join('|')})\b/i

      def self.in?(words)
        words.match?(PATTERN)
      end
    end
  end
end
