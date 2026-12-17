module Dude
  module Local
    class Section
      def self.stop(lines, start)
        following = lines[(start + 1)..].index { |line| line.match?(/\A#+ /) }
        following ? start + 1 + following : lines.length
      end
    end
  end
end
