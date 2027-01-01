require_relative '../../claude/session'
require_relative '../../dudes/roster'
require_relative '../../dudes/moves/trash/fork/notes'

module Dude
  module Local
    module Recap
      class Seat
        Session = Claude::Session
        Roster = Dudes::Roster
        ForkNotes = Dudes::Moves::Trash::Fork::Notes

        def initialize(id, claude: Env.claude, roster: Roster.new)
          @id = id
          @claude = claude
          @roster = roster
        end

        def call
          name = Session.new(@id, @claude).name
          row = @roster.row('dudes', name)
          return unless row && moved?(row)

          move(name, row['id'])
          @roster.reseat('dudes', name, @id)
        end

        private

        def move(name, old)
          ForkNotes.new(name).rename(old, @id) if old
        end

        def moved?(row)
          return false if row['removed'] || row['id'] == @id

          !Session.new(row['id'], @claude).live?
        end
      end
    end
  end
end
