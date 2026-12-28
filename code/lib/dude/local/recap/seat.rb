require_relative '../session'
require_relative '../../dudes/roster'

module Dude
  module Local
    module Recap
      class Seat
        def initialize(id, claude: Session.home, roster: Dudes::Roster.new)
          @id = id
          @claude = claude
          @roster = roster
        end

        def call
          name = Session.new(@id, @claude).name
          row = @roster.row('silos', name)
          @roster.reseat('silos', name, @id) if row && moved?(row)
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
