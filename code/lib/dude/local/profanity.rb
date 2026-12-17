module Dude
  module Local
    class Profanity
      PATTERN = /\b(?:fuck|cojon|pinga|repinga|puta|mierda|mofo|shit)\w{0,3}\b/i

      def self.in?(words)
        words.match?(PATTERN)
      end
    end
  end
end
