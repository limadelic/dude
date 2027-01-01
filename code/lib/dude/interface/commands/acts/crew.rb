require_relative '../../../refusal'
require_relative '../../../dudes/dom/store'
require_relative '../../../dudes/moves/mv_names'
require_relative '../../../dudes/moves/move_target'
require_relative '../../../dudes/moves/family'
require_relative '../../../dudes/parentage'

module Dude
  module Interface
    module Commands
      module Acts
        class Crew
          Family = Dudes::Moves::Family
          MoveTarget = Dudes::Moves::MoveTarget
          Store = Dudes::Dom::Store
          MvNames = Dudes::Moves::MvNames
          Parentage = Dudes::Parentage
          def initialize(registry, kit)
            @registry = registry
            @kit = kit
          end

          def known?(dom) = Store.new(@registry).known?(dom)

          def open!(dom) = Store.new(@registry).open!(dom)

          def label(dom) = @kit.label(dom)

          def dudes = @kit.dudes(@registry)

          def free!(dudes, name)
            @kit.free!(dudes, name, @registry)
            return unless aside.map(&:last).include?(name)

            raise Refusal, "#{name} is there already"
          end

          def check(dudes, dom)
            family = Family.new(dom, @registry)
            dudes.each { |dude| family.check(dude) }
          end

          def takeover
            return if aside.empty?

            @kit.takeover(@registry)
            reload
          end

          def rename(dudes, name, solos)
            MvNames.rename(dudes, name, @registry, solos)
            @kit.sort(dudes.first.dom) if dudes.first.dom
          end

          def fork?(dude) = Parentage.new(@registry.roster).fork?(dude.name)

          def unfork(dude, name, dom)
            @kit.unfork(dude.name, name, dom, @registry)
          end

          def rehome(dude, name, dom)
            reload
            @kit.rehome(name, dom, @registry)
            MoveTarget.new(name, dude.id, dude.dom)
          end

          def move(dudes, dom)
            family = Family.new(dom, @registry)
            moved = dudes.select { |dude| family.move(dude) }
            @kit.sort(dom) if moved.any?
          end

          def settle(dude) = Family.new(dude.dom, @registry).settle(dude)

          private

          def aside = @kit.aside(@registry)

          def reload = @registry = @kit.registry
        end
      end
    end
  end
end
