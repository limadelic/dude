module Dude
  module Local
    class Profanity
      WORDS = [
        'fuck(?:ing|ed|in|s|ers)?', 'motherfucker', 'shit(?:ty)?', 'bullshit',
        'cojon(?:es|azos)?', 'repinga', 'pinga(?:s)?', 'puta(?:s)?',
        'mierda', 'mofos?'
      ]
      PATTERN = /\b(?:#{WORDS.join('|')})\b/i

      def self.in?(words)
        words.match?(PATTERN)
      end
    end
  end
end
