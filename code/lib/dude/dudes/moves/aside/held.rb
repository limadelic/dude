require_relative '../../../files'

module Dude
  module Dudes
    module Moves
      class Aside
        class Held
          def initialize(registry, live)
            @registry = registry
            @live = live
          end

          def held_names(words)
            (@registry.removed_rows.keys & words).select { |name| held?(name) }
          end

          def held?(name)
            @live.any? do |job|
              job['name'] == name && job['sessionId'] != removed(name, 'id') &&
                job['state'] != 'stopped'
            end
          end

          def taken?(name, path)
            held?(name) ||
              (Files.exist?(path) && path != removed(name, 'home'))
          end

          def hidden?(row)
            name = row['name']
            @registry.removed.include?(name) &&
              (!held?(name) || row['sessionId'] == removed(name, 'id'))
          end

          private

          def removed(name, key) = @registry.removed_rows.dig(name, key)
        end
      end
    end
  end
end
