require_relative '../../claude/session'
require_relative '../../dudes/roster'
require_relative '../../dudes/sleep/trash/fork_files'

module Dude
  module Local
    module Recap
      class Seat
        Session = Claude::Session
        Roster = Dudes::Roster
        ForkFiles = Dudes::Sleep::Trash::ForkFiles

        def initialize(id, claude: Env.claude, roster: Roster.new)
          @id = id
          @claude = claude
          @roster = roster
        end

        def call
          name = Session.new(@id, @claude).name
          row = @roster.row('dudes', name)
          return unless row && moved?(row)

          @roster.reseat('dudes', name, @id)
          ForkFiles.new(name).rename(row['id'], @id)
        end

        private

        def moved?(row)
          return false if row['removed'] || row['id'] == @id

          !Session.new(row['id'], @claude).live?
        end
      end
    end
  end
end
