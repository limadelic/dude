module Dude
  module Silo
    class Parentage
      MARK = ' ⑂ '

      def initialize(roster)
        @roster = roster
      end

      def parent(name)
        return @roster[name]['parent'] if @roster.key?(name)

        name.split(MARK, 2).first if name.include?(MARK)
      end

      def fork?(name)
        !parent(name).nil?
      end

      def kind(name)
        @roster.dig(parent(name) || name, 'type')
      end

      def matches?(name, type, forks)
        (!forks || fork?(name)) && (type.nil? || kind(name) == type)
      end
    end
  end
end
