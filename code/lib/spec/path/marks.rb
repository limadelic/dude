module Spec
  module Path
    class Marks
      WORD = '@@HOME@@'

      def initialize(home)
        @home = home
      end

      def mark(text)
        text.gsub(@home, WORD)
      end

      def unmark(text)
        text.gsub(WORD, @home)
      end
    end
  end
end
