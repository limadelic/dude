module Dude
  module Local
    class Ruling
      def self.line(words)
        "- #{clean(words)}"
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
