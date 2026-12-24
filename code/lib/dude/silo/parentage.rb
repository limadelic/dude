module Dude
  module Silo
    class Parentage
      MARK = ' ⑂ '
      LOCAL_WORDS = { 'idol' => 'role', 'core' => 'role', 'solo' => 'gig' }

      def initialize(roster)
        @roster = roster
      end

      def parent(name)
        @roster.dig(name, 'parent')
      end

      def fork?(name)
        !@roster.dig(name, 'fork').nil?
      end

      def kind(name)
        @roster.dig(parent(name) || name, 'type')
      end

      def origin(name)
        owner = parent(name) || name
        idol = role(owner)
        return idol if idol && kind(owner) == 'idol' && kind(idol) == 'idol'

        owner
      end

      def local_word(name)
        LOCAL_WORDS[kind(name)] if origin(name) == name
      end

      private

      def role(name)
        name.split('.', 2).last if name.include?('.')
      end
    end
  end
end
