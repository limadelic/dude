require_relative 'held'
require_relative 'number'

module Dude
  module Dudes
    module Moves
      class Aside
        class Plan
          def initialize(registry, kit)
            @registry = registry
            @kit = kit
          end

          def call(words)
            live = @kit.live
            names = Held.new(@registry, live).held_names(words)
            numbered(names, Number.new(@registry, live, @kit))
          end

          private

          def numbered(names, number)
            names.each_with_object([]) do |name, plan|
              plan << [name, number.free_name(name, plan.map(&:last))]
            end
          end
        end
      end
    end
  end
end
