module Dude
  module Local
    class Section
      def self.heading?(line)
        line.match?(/\A#+ /) || line.chomp == '#'
      end

      def initialize(lines, name, level = '#+')
        @lines = lines
        @name = name
        @level = level
      end

      def start
        pattern = /\A#{@level} #{Regexp.escape(@name)}\z/
        @lines.index { |line| line.strip.match?(pattern) }
      end

      def stop
        rest = @lines[(start + 1)..]
        following = rest.index { |line| Section.heading?(line) }
        following ? start + 1 + following : @lines.length
      end

      def body
        start ? (start + 1)...stop : (0...0)
      end
    end
  end
end
