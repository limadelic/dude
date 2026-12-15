require 'json'
require 'cronex'
require_relative 'agents'
require_relative 'schedule'

module Dude
  module Loops
    class List
      def call
        rows = live_loops.flat_map { |dir, state| rows_for(dir, state) }
        table(rows)
      end

      private

      def live_loops
        job_states.select { |_dir, state| cron?(state) && live?(id(state)) }
      end

      def job_states
        Dir.glob("#{Dir.home}/.claude/jobs/*/state.json").map do |path|
          [File.dirname(path), JSON.parse(File.read(path))]
        end
      end

      def cron?(state)
        Array(state.dig('inFlight', 'kinds')).include?('session_cron')
      end

      def id(state)
        state['sessionId'][0, 8]
      end

      def live?(job_id)
        live_rows.any? { |row| row['id'] == job_id }
      end

      def rows_for(dir, state)
        name = name(state)
        schedule(dir, state).map do |task|
          [name, period(task), task['prompt']]
        end
      end

      def schedule(dir, state)
        Schedule.new(dir, state['sessionId'], state['forkParentSessionId']).call
      end

      def name(state)
        state['name'] || listed_name(id(state))
      end

      def listed_name(job_id)
        all_rows.find { |row| row['id'] == job_id }&.dig('name')
      end

      def period(task)
        Cronex::ExpressionDescriptor.new(task['cron']).description
      end

      def table(rows)
        name_width = rows.map { |row| row[0].to_s.size }.max.to_i
        period_width = rows.map { |row| row[1].size }.max.to_i
        rows.map do |name, text, prompt|
          format("%-#{name_width}s  %-#{period_width}s  %s", name, text, prompt)
        end
      end

      def all_rows
        @all_rows ||= agents.rows('--all')
      end

      def live_rows
        @live_rows ||= agents.rows
      end

      def agents
        @agents ||= Agents.new
      end
    end
  end
end
