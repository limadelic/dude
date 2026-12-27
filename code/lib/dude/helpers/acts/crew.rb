require_relative '../../dom/jobs/sort'
require_relative '../../dom/store'
require_relative '../../dudes/aside'
require_relative '../../dudes/moves/mv_names'
require_relative '../../dudes/moves/relocate/move'
require_relative '../../dudes/moves/rename'
require_relative '../../dudes/moves/unfork'
require_relative '../../refusal'
require_relative '../../transcript/dude_registry'
require_relative '../targets'
require_relative 'family'

module Dude
  module Helpers
    module Acts
      class Crew
        def initialize(words, registry, dom)
          @words = words
          @registry = registry
          @dom = dom
        end

        def known? = store.known?(@dom)

        def open! = store.open!(@dom)

        def dudes = Targets.new(@words, @registry, takeover: false).call

        def free!(dudes, name)
          Dude::Dudes::Moves::Rename.new(dudes, name, @registry).check
          return unless aside.map(&:last).include?(name)

          raise Refusal, "#{name} is there already"
        end

        def check(dudes) = dudes.each { |dude| family.check(dude) }

        def takeover
          return if aside.empty?

          Dude::Dudes::Aside.takeover(@registry, @words)
          reload
        end

        def rename(dudes, name)
          Dude::Dudes::Moves::MvNames.rename(dudes, name, @registry)
        end

        def rehome(dude, name)
          Dude::Dudes::Moves::Unfork.new(dude.name, name, @dom, @registry).call
          reload
          Dude::Dudes::Moves::Relocate::Move.new(name, @dom, @registry).call
          MoveTarget.new(name, dude.id, dude.dom)
        end

        def move(dudes)
          movers = family
          moved = dudes.select { |dude| movers.move(dude) }
          Dude::Dom::Jobs::Sort.new(@dom).call if moved.any?
        end

        private

        def store = Dude::Dom::Store.new(@registry)

        def family = Family.new(@dom, @registry)

        def aside = Dude::Dudes::Aside.plan(@registry, @words)

        def reload = @registry = Dude::Transcript::DudeRegistry.new.tap(&:load)
      end
    end
  end
end
