module Dude
  module Start
    class Uninstall
      class Eviction
        class Links
          def initialize(dom, roster)
            @dom = dom
            @roster = roster
          end

          def run(gone)
            plan = @dom.plan
            stop = @roster.stop(gone, plan.leaving)
            return plan.notes + stop if stop

            notes, failed = @dom.move(plan)
            plan.notes + notes + @roster.run(gone, plan.leaving - failed)
          end
        end
      end
    end
  end
end
