require_relative '../../../files'

module Dude
  module Dudes
    module Moves
      class Aside
        class Number
          def initialize(registry, live, kit)
            @registry = registry
            @live = live
            @kit = kit
          end

          def free_name(name, taken)
            (1..).lazy.map { |n| "#{name.sub(/\d+\z/, '')}#{n}" }
              .find { |free| free?(free, name, taken) }
          end

          private

          def free?(free, name, taken)
            !taken.include?(free) && !@kit.taken?(free, @live) &&
              !@registry.removed.include?(free) &&
              !folder?(free, @registry.removed_rows.dig(name, 'home'))
          end

          def folder?(free, home)
            home && Files.exist?(File.join(File.dirname(home), free))
          end
        end
      end
    end
  end
end
