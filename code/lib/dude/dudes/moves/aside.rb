require_relative 'mv_names'
require_relative 'aside/held'
require_relative 'aside/kit'
require_relative 'aside/number'
require_relative 'aside/plan'

module Dude
  module Dudes
    module Moves
      class Aside
        MvNames = Moves::MvNames

        def self.takeover(
          registry, words, kit = Kit.new(registry, settings: nil)
        )
          plan(registry, words, kit).each do |name, free|
            new(name, registry, kit).call(free)
          end
        end

        def self.plan(registry, words, kit = Kit.new(registry))
          Plan.new(registry, kit).call(words)
        end

        def self.taken?(name, registry, rows, home)
          Held.new(registry, rows).taken?(name, home.path)
        end

        def self.hidden?(registry, live, row)
          Held.new(registry, live).hidden?(row)
        end

        def self.names(registry)
          registry.removed +
            registry.removed_rows.values.filter_map { |row| row['was'] }
        end

        def self.free_name(
          name, registry, taken, kit = Kit.new(registry),
          home = registry.removed_rows.dig(name, 'home')
        )
          Number.new(registry, kit.live, kit).free_name(name, taken, home)
        end

        def initialize(name, registry, kit = Kit.new(registry))
          @name = name
          @registry = registry
          @kit = kit
        end

        def call(free = Aside.free_name(@name, @registry, [], @kit))
          shared = @kit.move(@name, free)
          @kit.retitle(shared ? nil : MvNames.removed_home(free), @name, free)
          @kit.mark_was(free, @name)
          free
        end
      end
    end
  end
end
