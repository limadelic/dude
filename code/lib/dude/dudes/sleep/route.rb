require_relative '../../claude/cli'
require_relative 'run/row'
require_relative '../../claude/agents'

module Dude
  module Dudes
    module Sleep
      class Route
        Agents = Claude::Agents
        Row = Run::Row
        Named = Claude::Failure::Named

        def initialize(name, session, agents = Agents.new)
          @name = name
          @session = session
          @agents = agents
        end

        def live
          @agents.rows.find { |row| row['name'] == @name } ||
            Row.find(@agents.rows, @session, @name)
        end

        def stopped
          rows = @agents.rows('--all').select { |row| row['id'] }
          Row.find(rows, @session, @name) || by_name(rows)
        end

        private

        def by_name(rows)
          found = rows.select { |row| row['name'] == @name }
          return found.first if found.size < 2

          ids = found.map { |row| row['id'] }.join(', ')
          raise Named, "#{@name} has #{found.size} sessions: #{ids}"
        end
      end
    end
  end
end
