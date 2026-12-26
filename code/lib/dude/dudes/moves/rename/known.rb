require_relative '../../../loops/agents'
require_relative '../../../helpers/lookup'
require_relative '../../birth/name_taken'

module Dude
  module Dudes
    module Moves
      class Rename
        class Known
          attr_reader :rows, :live

          def initialize(registry)
            @registry = registry
            @rows = registry.retired.known_rows
            @live = Loops::Agents.new.rows('--all')
          end

          def id(name)
            row = @rows.fetch(name, {})
            return row['id'] if row['removed']

            Helpers::Lookup.new(@live).id(name, row)
          end

          def taken?(name, dude)
            Birth::NameTaken.new(name, @registry, others(dude)).call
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
