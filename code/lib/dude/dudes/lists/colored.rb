require_relative '../../claude/job/reader'
require_relative '../../claude/agents'
require_relative 'session_colors'

module Dude
  module Dudes
    module Lists
      class Colored
        Agents = Claude::Agents
        Reader = Claude::Job::Reader

        def initialize(agents = Agents.new, jobs = Reader.new)
          @agents = agents
          @jobs = jobs
        end

        def names(registry)
          colors = SessionColors.new(@jobs.call)
          rows = @agents.rows('--all')
          rostered(registry, colors, rows) | live(colors, rows)
        end

        private

        def rostered(registry, colors, rows)
          registry.roster.select do |name, data|
            colors.row_colored?(data, row_of(rows, name))
          end.keys
        end

        def row_of(rows, name)
          rows.find { |row| row['name'] == name }
        end

        def live(colors, rows)
          rows.select { |row| colors.colored?(row['sessionId']) }
            .map { |row| row['name'] }
        end
      end
    end
  end
end
