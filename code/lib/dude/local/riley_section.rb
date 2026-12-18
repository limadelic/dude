require_relative 'section'

module Dude
  module Local
    class RileySection
      HEADING = '## Riley'

      def initialize(lines)
        @lines = lines
      end

      def edit(replace, appends)
        section = Section.new(@lines, HEADING)
        return @lines unless section.start && (replace || appends.any?)

        body = replace ? [replace] : rows(@lines[section.body])
        head = @lines[0..section.start]
        head + body + appends + gap(section.stop) + @lines[section.stop..]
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
