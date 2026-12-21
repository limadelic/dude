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

      def fork_named?(name, query)
        fork?(name) && [name, @roster[name]['fork']].any? do |value|
          File.fnmatch(query, value)
        end
      end

      def kind(name)
        @roster.dig(parent(name) || name, 'type')
      end

      def named?(name, query, forks)
        owner = parent(name) || name
        fork?(name) == forks &&
          (owner == query || idol_role(name, owner, query) == query)
      end

      private

      def idol_role(name, owner, query)
        role(owner) if kind(name) == 'idol' && kind(query) != 'idol'
      end

      def role(name)
        name.split('.', 2).last if name.include?('.')
      end
    end
  end
end
