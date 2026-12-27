require_relative '../../dom/jobs/move'
require_relative '../../dudes/moves/relocate/dom'
require_relative '../../dudes/roster'

module Dude
  module Helpers
    module Acts
      class Mover
        def initialize(dom, registry)
          @dom = dom
          @registry = registry
        end

        def check(dude) = job(dude).check

        def move(dude)
          job(dude).call
          set_row(dude.name)
          Dude::Dudes::Moves::Relocate::Dom.move(dude, @dom)
        end

        private

        def job(dude) = Dude::Dom::Jobs::Move.new(@dom, dude.name)

        def set_row(name)
          return unless @registry.roster.key?(name)

          Dude::Dudes::Roster.new.move('silos', name, @dom)
        end
      end
    end
  end
end
