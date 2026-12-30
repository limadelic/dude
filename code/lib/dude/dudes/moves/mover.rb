require_relative '../dom/jobs/move'
require_relative '../../dudes/moves/relocate/dom'
require_relative '../../dudes/roster'

module Dude
  module Dudes
    module Moves
      class Mover
        Move = Dom::Jobs::Move
        Roster = Dudes::Roster
        RelocateDom = Dude::Dudes::Moves::Relocate::Dom

        def initialize(
          dom, registry, jobs: Move,
          roster: Roster.new,
          homes: RelocateDom
        )
          @dom = dom
          @registry = registry
          @jobs = jobs
          @roster = roster
          @homes = homes
        end

        def check(dude) = job(dude).check

        def move(dude)
          dude_job = job(dude)
          dude_job.call if dude_job.live?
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
