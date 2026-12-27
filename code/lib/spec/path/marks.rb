module Spec
  module Path
    class Marks
      def initialize(home, bin)
        pairs = [[home, '@@HOME@@'], [bin, '@@BIN@@']]
        @pairs = pairs.reject { |path, _| path.nil? }
      end

      def mark(text)
        @pairs.reduce(text) { |out, (path, word)| out.gsub(path, word) }
      end

      def unmark(text)
        @pairs.reduce(text) { |out, (path, word)| out.gsub(word, path) }
      end
    end
  end
end
