module Dude
  module Local
    class Size
      def self.of(text)
        text.each_char.sum { |char| width(char) }
      end

      def self.cut(text, limit)
        used = 0
        text.each_char.take_while { |char| (used += width(char)) <= limit }.join
      end

      def self.width(char)
        char.ord > 0xFFFF ? 2 : 1
      end

      private_class_method :width
    end
  end
end
