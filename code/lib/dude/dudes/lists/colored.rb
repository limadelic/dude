require_relative '../../job/reader'
require_relative '../../loops/agents'
require_relative 'session_colors'

module Dude
  module Dudes
    module Lists
      class Colored
        def initialize(agents = Loops::Agents.new, jobs = Job::Reader.new)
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
            colors.roster_colored?(
              data, rows.find { |row|
                      row['name'] == name
                    }
            )
          end.keys
        end

        def live(colors, rows)
          rows.select { |row| colors.colored?(row['sessionId']) }
            .map { |row| row['name'] }
        end
      end
    end
  end
end
