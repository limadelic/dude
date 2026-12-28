module Dude
  module Local
    def self.section(...) = Key.section(...)
    def self.the_section(...) = Key.the_section(...)

    module Key
      def self.section(...) = Section.new(...)
      def self.the_section = Section

      class Section
        def self.heading?(line, depth = '#+')
          line.match?(/\A#{depth} /) || line.chomp == '#'
        end

        def initialize(lines, name, level = '#+', depth = '#+')
          @lines = lines
          @name = name
          @level = level
          @depth = depth
        end

        def start
          pattern = /\A#{@level} #{Regexp.escape(@name)}\z/
          @lines.index { |line| line.rstrip.match?(pattern) }
        end

        def stop
          rest = @lines[(start + 1)..]
          following = rest.index { |line| Section.heading?(line, @depth) }
          following ? start + 1 + following : @lines.length
        end

        def body
          start ? (start + 1)...stop : (0...0)
        end
      end
    end
  end
end
