require_relative '../../terminal'
require_relative '../../dudes/parentage'
require_relative 'move_target'
require_relative 'mover'

module Dude
  module Dudes
    module Moves
      class Family
        Parentage = Dudes::Parentage
        def initialize(dom, registry, mover = Mover.new(dom, registry))
          @dom = dom
          @registry = registry
          @mover = mover
          @moved = []
        end

        def check(dude, seen = [])
          return if seen.include?(dude.name) || in?(dude)

          seen << dude.name
          @mover.check(dude)
          forks(dude).each { |fork| check(fork, seen) }
        end

        def move(dude)
          return if @moved.include?(dude.name)
          return say_in(dude) if in?(dude)

          transfer(dude)
          forks(dude).each { |fork| move(fork) }
          true
        end

        def settle(dude)
          @moved << dude.name
          @mover.move(dude)
        end

        def forks(dude)
          rows = @registry.roster
          fork_names(dude, rows).map do |name|
            MoveTarget.new(name, rows[name]['id'], dude.dom)
          end
        end

        def fork_names(dude, rows)
          owner = Parentage.new(rows)
          rows.keys
            .select { |name| owner.parent(name) == dude.name }
            .select { |name| owner.dom(name) == dude.dom }
        end

        private

        def in?(dude) = dude.dom == @dom

        def say_in(dude) = Terminal.puts("#{dude.name} is in #{@dom} already")

        def transfer(dude)
          settle(dude)
          from = label(dude.dom)
          Terminal.puts "moved #{dude.name}: #{from} → #{label(@dom)}"
        end

        def label(dom)
          return 'no dom' unless dom

          @registry.doms.dig(dom, 'label').to_s.delete_prefix('~/')
        end
      end
    end
  end
end
