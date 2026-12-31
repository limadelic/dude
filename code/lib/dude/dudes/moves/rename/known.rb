require_relative '../../../claude/agents'
require_relative '../../lookup'
require_relative '../../birth/name_taken'

module Dude
  module Dudes
    module Moves
      class Rename
        class Known
          NameTaken = Birth::NameTaken
          Agents = Claude::Agents
          Lookup = Dudes::Lookup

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
            NameTaken.new(name, @registry, others(dude)).call ||
              @registry.removed.include?(name)
          end

          private

          def others(dude)
            @live.reject { |row| row['sessionId'] == id(dude) }
          end
        end
      end
    end
  end
end
