module Dude
  module Silo
    class Parentage
      MARK = ' ⑂ '

      def initialize(roster)
        @roster = roster
      end

      def parent(name)
        @roster.dig(name, 'parent')
      end

      def fork?(name)
        !@roster.dig(name, 'fork').nil?
      end
    end
  end
end
