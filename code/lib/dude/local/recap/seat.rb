require_relative '../../claude/session'
require_relative '../../dudes/roster'

module Dude
  module Local
    module Recap
      class Seat
        Session = Claude::Session
        Roster = Dudes::Roster

        def initialize(id, claude: Env.claude, roster: Roster.new)
          @id = id
          @claude = claude
          @roster = roster
        end

        def call
          name = Session.new(@id, @claude).name
          row = @roster.row('dudes', name)
          @roster.reseat('dudes', name, @id) if row && moved?(row)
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
