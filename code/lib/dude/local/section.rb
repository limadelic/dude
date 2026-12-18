module Dude
  module Local
    class Section
      def self.heading?(line)
        line.match?(/\A#+ /) || line.chomp == '#'
      end

      def initialize(lines, name)
        @lines = lines
        @name = name
      end

      def start
        @lines.index { |line| line.strip == @name }
      end

      def stop
        rest = @lines[(start + 1)..]
        following = rest.index { |line| Section.heading?(line) }
        following ? start + 1 + following : @lines.length
      end

      def span
        start ? start...stop : (0...0)
      end

      def body
        start ? (start + 1)...stop : (0...0)
      end
    end
  end
end
