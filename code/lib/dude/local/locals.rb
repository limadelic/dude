require_relative 'section'

module Dude
  module Local
    class Locals
      HEADING = '# Locals'

      def initialize(lines)
        @lines = lines
        @section = Section.new(lines, HEADING)
      end

      def rulings
        @lines.each_index.reject { |i| @section.body.cover?(i) }
      end

      def outside(at)
        return at unless @section.start

        at.between?(@section.start + 1, @section.stop) ? @section.start : at
      end
    end
  end
end
