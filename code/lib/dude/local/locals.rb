require_relative 'section'

module Dude
  module Local
    class Locals
      HEADING = '# Locals'

      def initialize(lines)
        @lines = lines
      end

      def rulings
        @lines.each_index.reject { |i| rows.cover?(i) }
      end

      def outside(at)
        return at unless start

        at.between?(start + 1, section_end) ? start : at
      end

      private

      def rows
        return (0...0) unless start

        (start + 1)...section_end
      end

      def start
        @lines.index { |line| line.strip == HEADING }
      end

      def section_end
        Section.stop(@lines, start)
      end
    end
  end
end
