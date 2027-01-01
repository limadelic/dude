require_relative '../../../claude/agents'
require_relative '../../lookup'
require_relative '../../birth/name_taken'
require_relative '../../sleep/parked'

module Dude
  module Dudes
    module Moves
      class Rename
        class Known
          NameTaken = Birth::NameTaken
          Agents = Claude::Agents
          Lookup = Dudes::Lookup
          Parked = Sleep::Parked

          attr_reader :rows, :live

          def initialize(registry)
            @registry = registry
            @rows = registry.retired.known_rows
            @live = Agents.new.rows('--all')
          end

          def id(name)
            row = @rows.fetch(name, {})
            Lookup.new(@live).id(name, row)
          end

          def taken?(name, dude)
            return false if own_parked?(name, dude)

            NameTaken.new(name, @registry, others(dude)).call ||
              @registry.removed.include?(name)
          end

          private

          def own_parked?(name, dude)
            row = Parked.new.read[name]
            row && row['id'] == id(dude)
          end

          def others(dude)
            @live.reject { |row| row['sessionId'] == id(dude) }
          end
        end
      end
    end
  end
end
