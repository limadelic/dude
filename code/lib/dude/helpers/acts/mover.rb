require_relative '../../dom/jobs/move'
require_relative '../../dudes/moves/relocate/dom'
require_relative '../../dudes/roster'

module Dude
  module Helpers
    module Acts
      class Mover
        def initialize(
          dom, registry, jobs: Dude::Dom::Jobs::Move,
          roster: Dude::Dudes::Roster.new,
          homes: Dude::Dudes::Moves::Relocate::Dom
        )
          @dom = dom
          @registry = registry
          @jobs = jobs
          @roster = roster
          @homes = homes
        end

        def check(dude) = job(dude).check

        def move(dude)
          job(dude).call
          set_row(dude.name)
          @homes.move(dude, @dom)
        end

        private

        def job(dude) = @jobs.new(@dom, dude.name)

        def set_row(name)
          return unless @registry.roster.key?(name)

          @roster.move('dudes', name, @dom)
        end
      end
    end
  end
end
