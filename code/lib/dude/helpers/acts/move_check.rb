require_relative '../../dom/jobs/move'
require_relative '../../dudes/moves/rename'
require_relative '../../dudes/aside'
require_relative '../../dudes/parentage'
require_relative '../../refusal'

module Dude
  module Helpers
    module Acts
      class MoveCheck
        def initialize(registry, dom, words)
          @registry = registry
          @dom = dom
          @words = words
        end

        def dudes(dudes)
          dudes.each { |dude| check(dude, []) }
        end

        def rename(dudes, name)
          renamer = Dude::Dudes::Moves::Rename.new(dudes, name, @registry)
          renamer.check
          clash = Dude::Dudes::Aside.plan(@registry, @words).map(&:last)
          return renamer unless clash.include?(name)

          raise Refusal, "#{name} is there already"
        end

        def forks(dude)
          roster = @registry.roster
          owner = Dude::Dudes::Parentage.new(roster)
          roster.keys
            .select { |name| owner.parent(name) == dude.name }
            .select { |name| owner.dom(name) == dude.dom }
            .map { |name| MoveTarget.new(name, roster[name]['id'], dude.dom) }
        end

        private

        def check(dude, seen)
          return if seen.include?(dude.name) || dude.dom == @dom

          seen << dude.name
          Dude::Dom::Jobs::Move.new(@dom, dude.name).check
          forks(dude).each { |fork| check(fork, seen) }
        end
      end
    end
  end
end
