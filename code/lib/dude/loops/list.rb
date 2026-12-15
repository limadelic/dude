require 'json'
require 'cronex'
require_relative 'agents'
require_relative 'schedule'

module Dude
  module Loops
    class List
      EXPIRY_MS = 30 * 24 * 60 * 60 * 1000

      def initialize(now = Time.now)
        @now = now
      end

      def call
        table(rows)
      end

      def rows
        found = live_loops.flat_map { |dir, state| rows_for(dir, state) }
        found.sort_by { |name, _text, _prompt, id, _session| [name.to_s, id] }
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
        tasks(dir, state).map do |id, task|
          [name, period(task), task['prompt'], id, state['sessionId']]
        end
      end

      def tasks(dir, state)
        Schedule.new(dir, state['sessionId'], state['forkParentSessionId'])
          .call
          .reject { |_id, task| expired?(task) }
          .uniq { |_id, task| task.values_at('cron', 'prompt') }
      end

      def expired?(task)
        return false if task['recurring'] == false || !task['createdAt']

        @now.to_i * 1000 - task['createdAt'] > EXPIRY_MS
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
        index, name, period = widths(rows)
        pattern = "%-#{index}d  %-#{name}s  %-#{period}s  %s"
        rows.each_with_index.map do |(label, text, prompt, _id, _session), i|
          format(pattern, i + 1, label, text, prompt)
        end
      end

      def widths(rows)
        [
          rows.size.to_s.size,
          rows.map { |row| row[0].to_s.size }.max.to_i,
          rows.map { |row| row[1].size }.max.to_i
        ]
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
