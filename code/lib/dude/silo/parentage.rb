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

      def named?(name, query, forks)
        owner = parent(name) || name
        fork?(name) == forks &&
          (owner == query || idol_role(name, owner) == query)
      end

      private

      def idol_role(name, owner)
        role(owner) if kind(name) == 'idol'
      end

      def role(name)
        name.split('.', 2).last if name.include?('.')
      end
    end
  end
end
