require_relative '../../dom/jobs/sort'
require_relative '../../dom/store'
require_relative '../../dudes/aside'
require_relative '../../dudes/moves/mv_names'
require_relative '../../dudes/moves/relocate/move'
require_relative '../../dudes/moves/rename'
require_relative '../../dudes/moves/unfork'
require_relative '../../transcript/dude_registry'
require_relative '../target/targets'
require_relative 'family'

module Dude
  module Helpers
    module Acts
      class Kit
        Moves = Dudes::Moves
        include Moves
        Store = Dom::Store
        Targets = Helpers::Target::Targets
        DudeRegistry = Transcript::DudeRegistry

        Sort = Dom::Jobs::Sort
        Aside = Dudes::Aside
        Move = Dudes::Moves::Relocate::Move

        def initialize(words)
          @words = words
        end

        def store(registry) = Store.new(registry)

        def dudes(registry)
          Targets.new(@words, registry, takeover: false).call
        end

        def free!(dudes, name, registry)
          Rename.new(dudes, name, registry).check
        end

        def aside(registry) = Aside.plan(registry, @words)

        def takeover(registry)
          Aside.takeover(registry, @words)
        end

        def rename(dudes, name, registry)
          MvNames.rename(dudes, name, registry)
        end

        def unfork(old, name, dom, registry)
          Unfork.new(old, name, dom, registry).call
        end

        def rehome(name, dom, registry)
          Move.new(name, dom, registry).call
        end

        def family(dom, registry) = Family.new(dom, registry)

        def sort(dom) = Sort.new(dom).call

        def registry = DudeRegistry.new.tap(&:load)
      end
    end
  end
end
