require_relative '../claude'
require_relative 'run/row'
require_relative '../../loops/agents'

module Dude
  module Dudes
    module Sleep
      class Route
        Agents = Loops::Agents

        def initialize(name, session, agents = Agents.new)
          @name = name
          @session = session
          @agents = agents
        end

        def live
          @agents.rows.find { |row| row['name'] == @name } ||
            Run.row.find(@agents.rows, @session, @name)
        end

        def stopped
          rows = @agents.rows('--all').select { |row| row['id'] }
          Run.row.find(rows, @session, @name) || by_name(rows)
        end

        private

        def by_name(rows)
          found = rows.select { |row| row['name'] == @name }
          return found.first if found.size < 2

          ids = found.map { |row| row['id'] }.join(', ')
          raise Claude.named, "#{@name} has #{found.size} sessions: #{ids}"
        end
      end
    end
  end
end
