module Dude
  module Dudes
    module Moves
      class Rename
        class Plan
          def initialize(names, ids, homes, agents, solos)
            @names = names
            @ids = ids
            @homes = homes
            @agents = agents
            @solos = solos
          end

          def moves
            [park, *sessions, roster, trash, [:folder]]
          end

          private

          def park = [:park, @names, @homes, @agents]

          def sessions
            @names.map do |old, new|
              [:session, @ids[old], new, @homes, @agents]
            end
          end

          def roster = [:roster, @names, @homes, @solos]

          def trash = [:trash, @names, @homes, @agents]
        end
      end
    end
  end
end
