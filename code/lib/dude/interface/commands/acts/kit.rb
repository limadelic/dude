require_relative '../../../dudes/dom/jobs/label'
require_relative '../../../dudes/dom/jobs/sort'
require_relative '../../../dudes/moves/aside'
require_relative '../../../dudes/moves/mv_names'
require_relative '../../../dudes/moves/relocate/move'
require_relative '../../../dudes/moves/rename'
require_relative '../../../dudes/moves/unfork'
require_relative '../../../dudes/roster/reader'
require_relative '../../target/targets'

module Dude
  module Interface
    module Commands
      module Acts
        class Kit
          include Dudes::Moves
          Targets = Interface::Target::Targets
          Reader = Dudes::Roster::Reader
          Sort = Dudes::Dom::Jobs::Sort
          Label = Dudes::Dom::Jobs::Label
          Aside = Dudes::Moves::Aside
          Move = Dudes::Moves::Relocate::Move

          def initialize(words)
            @words = words
          end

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

          def unfork(old, name, dom, registry)
            Unfork.new(old, name, dom, registry).call
          end

          def rehome(name, dom, registry)
            Move.new(name, dom, registry).call
          end

          def sort(dom) = Sort.new(dom).call

          def label(dom) = Label.new(dom, registry).call

          def registry = Reader.new.tap(&:load)
        end
      end
    end
  end
end
