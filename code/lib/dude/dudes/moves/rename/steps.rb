require_relative '../../sleep/parked'
require_relative '../../roster'
require_relative '../session_rename'
require_relative 'family'
require_relative '../trash/rows'

module Dude
  module Dudes
    module Moves
      class Rename
        class Steps
          Parked = Sleep::Parked
          Rows = Trash::Rows

          def initialize(folder)
            @folder = folder
          end

          def play(moves)
            moves.each { |kind, *args| send(kind, *args) }
          end

          private

          def park(names, homes, agents)
            Parked.new.rename(names, homes, agents)
          end

          def session(id, new, homes, agents)
            SessionRename.new(id, new, homes, agents).call
          end

          def roster(names, homes, solos)
            Roster.new.rename(names, homes, solos)
          end

          def trash(names, homes, agents)
            Rows.new.rename(names, Family, homes, agents)
          end

          def folder = @folder.call
        end
      end
    end
  end
end
