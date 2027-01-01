require_relative 'moves/trash/rows'

module Dude
  module Dudes
    class Parentage
      Rows = Dudes::Moves::Trash::Rows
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

      def answering(word)
        return [word] if @roster.key?(word)

        @roster.keys.select { |name| name.end_with?(".#{word}", "⑂ #{word}") }
      end

      def fork_named?(name, query)
        fork?(name) && [name, @roster[name]['fork']].any? do |value|
          File.fnmatch(query, value)
        end
      end

      def dom(name)
        @roster.dig(name, 'dom') || parent_row(name)&.dig('dom')
      end

      def parent_row(name) = row_of(parent(name))

      def row_of(name)
        @roster[name] || Rows.new.row(name) if name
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

      def local_word(name)
        LOCAL_WORDS[kind(name)] if origin(name) == name
      end

      def named?(name, query, forks)
        owner = parent(name) || name
        fork?(name) == forks &&
          (owner == query || idol_role(name, owner, query, forks) == query)
      end

      def idol_of(name)
        idol = role(name)
        idol if idol && idol?(idol)
      end

      private

      def idol_role(name, owner, query, forks)
        role(owner) if idol?(name) && (forks || !idol?(query))
      end

      def idol?(name) = kind(name) == 'idol'

      def role(name)
        name.split('.', 2).last if name.include?('.')
      end
    end
  end
end
