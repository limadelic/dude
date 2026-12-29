require_relative '../../sleep/parked'
require_relative '../../roster'
require_relative '../session_rename'

module Dude
  module Dudes
    module Moves
      class Rename
        class Steps
          Parked = Sleep::Parked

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

          def roster(names, homes)
            Roster.new.rename(names, homes)
          end

          def folder = @folder.call
        end
      end
    end
  end
end
