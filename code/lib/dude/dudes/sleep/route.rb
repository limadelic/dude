require_relative '../claude'
require_relative 'run/row'
require_relative 'parked'
require_relative '../../loops/agents'

module Dude
  module Dudes
    module Sleep
      class Route
        def initialize(name, session, folder, parked = Parked.new,
          agents = Loops::Agents.new)
          @name = name
          @session = session
          @folder = folder
          @parked = parked
          @agents = agents
        end

        def live
          @agents.rows.find { |row| row['name'] == @name } ||
            Run::Row.find(@agents.rows, @session, @name)
        end

        def stopped
          rows = @agents.rows('--all').select { |row| row['id'] }
          Run::Row.find(rows, @session, @name) || by_name(rows)
        end

        def parked
          return if stopped

          @parked.read[@name]
        end

        def cwd
          row = stopped
          return row['cwd'] if row

          found = parked
          return File.expand_path(@folder || found['cwd']) if found

          File.expand_path(@folder) if @folder
        end

        private

        def by_name(rows)
          found = rows.select { |row| row['name'] == @name }
          return found.first if found.size < 2

          ids = found.map { |row| row['id'] }.join(', ')
          raise Claude::Failed, "#{found.size} sessions: #{ids}"
        end
      end
    end
  end
end
