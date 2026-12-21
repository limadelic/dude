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

      def origin(name)
        owner = parent(name) || name
        idol = role(owner)
        return idol if idol && idol?(owner) && idol?(idol)

        owner
      end

      def named?(name, query, forks)
        owner = parent(name) || name
        fork?(name) == forks &&
          (owner == query || idol_role(name, owner, query, forks) == query)
      end

      private

      def idol?(name) = @roster.dig(name, 'type') == 'idol'

      def idol_role(name, owner, query, forks)
        role(owner) if kind(name) == 'idol' && (forks || kind(query) != 'idol')
      end

      def role(name)
        name.split('.', 2).last if name.include?('.')
      end
    end
  end
end
