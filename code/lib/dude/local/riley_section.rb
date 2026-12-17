require_relative 'section'

module Dude
  module Local
    class RileySection
      HEADING = '## Riley'

      def initialize(lines)
        @lines = lines
      end

      def edit(replace, appends)
        start = @lines.index { |line| line.strip == HEADING }
        return @lines unless start && (replace || appends.any?)

        stop = Section.stop(@lines, start)
        body = replace ? [replace] : rows(@lines[start + 1...stop])
        @lines[0..start] + body + appends + gap(stop) + @lines[stop..]
      end

      private

      def gap(stop)
        stop < @lines.length ? [''] : []
      end

      def rows(lines)
        lines.reject { |line| line.strip.empty? }
      end
    end
  end
end
