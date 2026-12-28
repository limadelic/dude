require_relative '../../terminal'
require_relative '../../dudes/parentage'
require_relative '../target/move_target'
require_relative 'mover'

module Dude
  module Helpers
    module Acts
      class Family
        def initialize(
          dom, registry, mover = Mover.new(dom, registry), out = Terminal.output
        )
          @dom = dom
          @registry = registry
          @mover = mover
          @out = out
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
          return @out.puts("#{dude.name} is in #{@dom} already") if in?(dude)

          transfer(dude)
          forks(dude).each { |fork| move(fork) }
          true
        end

        def forks(dude)
          rows = @registry.roster
          fork_names(dude, rows).map do |name|
            Target::MoveTarget.new(name, rows[name]['id'], dude.dom)
          end
        end

        def fork_names(dude, rows)
          owner = Dude::Dudes::Parentage.new(rows)
          rows.keys
            .select { |name| owner.parent(name) == dude.name }
            .select { |name| owner.dom(name) == dude.dom }
        end

        private

        def in?(dude) = dude.dom == @dom

        def transfer(dude)
          @moved << dude.name
          @mover.move(dude)
          @out.puts "moved #{dude.name}: #{label(dude.dom)} → #{label(@dom)}"
        end

        def label(dom)
          return 'no dom' unless dom

          @registry.doms.dig(dom, 'label').to_s.delete_prefix('~/')
        end
      end
    end
  end
end
