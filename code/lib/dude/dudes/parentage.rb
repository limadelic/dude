module Dude
  module Dudes
    def self.mark = Parentage.mark
    def self.parentage(...) = Parentage.new(...)

    class Parentage
      def self.mark = MARK

      MARK = ' ⑂ '
      LOCAL_WORDS = { 'idol' => 'role', 'core' => 'role', 'solo' => 'gig' }

      def self.row(name, id)
        parent, fork = name.split(MARK, 2)
        return { 'id' => id, 'type' => 'solo' } unless fork

        { 'id' => id, 'parent' => parent, 'fork' => fork }
      end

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

      def dom(name)
        @roster.dig(name, 'dom') || @roster.dig(parent(name), 'dom')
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

      def named?(name, query, forks)
        owner = parent(name) || name
        fork?(name) == forks &&
          (owner == query || idol_role(name, owner, query, forks) == query)
      end

      private

      def idol_role(name, owner, query, forks)
        role(owner) if kind(name) == 'idol' && (forks || kind(query) != 'idol')
      end

      def role(name)
        name.split('.', 2).last if name.include?('.')
      end
    end
  end
end
