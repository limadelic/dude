require_relative '../job/reader'
require_relative '../loops/agents'
require_relative 'session_colors'

module Dude
  module Silo
    class Colored
      def initialize(
        registry, agents = Loops::Agents.new, jobs = Job::Reader.new
      )
        @registry = registry
        @agents = agents
        @jobs = jobs
      end

      def names
        colors = SessionColors.new(@jobs.call)
        rows = @agents.rows('--all')
        rostered(colors, rows) | live(colors, rows)
      end

      private

      def rostered(colors, rows)
        @registry.roster.select do |name, data|
          colors.roster_colored?(data, rows.find { |row| row['name'] == name })
        end.keys
      end

      def live(colors, rows)
        rows.select { |row| colors.colored?(row['sessionId']) }
          .map { |row| row['name'] }
      end
    end
  end
end
