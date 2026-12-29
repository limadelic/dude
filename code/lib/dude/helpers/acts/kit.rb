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
        Store = Dom::Store
        Targets = Helpers::Target::Targets
        DudeRegistry = Transcript::DudeRegistry

        Sort = Dom::Jobs::Sort

        def initialize(words)
          @words = words
        end

        def store(registry) = Store.new(registry)

        def dudes(registry)
          Targets.new(@words, registry, takeover: false).call
        end

        def free!(dudes, name, registry)
          Dudes.rename(dudes, name, registry).check
        end

        def aside(registry) = Dudes.aside.plan(registry, @words)

        def takeover(registry)
          Dudes.aside.takeover(registry, @words)
        end

        def rename(dudes, name, registry)
          Dudes.names_class.rename(dudes, name, registry)
        end

        def unfork(old, name, dom, registry)
          Dudes.unfork(old, name, dom, registry).call
        end

        def rehome(name, dom, registry)
          Dudes.move(name, dom, registry).call
        end

        def family(dom, registry) = Family.new(dom, registry)

        def sort(dom) = Sort.new(dom).call

        def registry = DudeRegistry.new.tap(&:load)
      end
    end
  end
end
