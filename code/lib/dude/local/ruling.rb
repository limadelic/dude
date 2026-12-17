module Dude
  module Local
    class Ruling
      KEY = '[\w-]+(?: [\w-]+)*'

      def self.line(key, words)
        "- #{key}: #{clean(words)}"
      end

      def self.riley(words)
        "\"#{clean(words)}\""
      end

      def self.clean(words)
        words.tr('"', "'")
      end
    end
  end
end
