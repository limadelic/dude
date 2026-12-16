require 'json'
require 'time'
require_relative '../loops/agents'

module Dude
  module Nags
    class List
      DAY = 86_400
      HOUR = 3600

      def call
        table(rows)
      end

      def rows
        blocked_jobs.sort_by { |name, _age, _detail, path| [name.to_s, path] }
      end

      private

      def blocked_jobs
        job_states.select { |_path, state| state['state'] == 'blocked' }
          .map { |path, state|
          [
            name(state), age(state), state['detail'].to_s,
            path
          ]
        }
      end

      def job_states
        Dir.glob("#{Dir.home}/.claude/jobs/*/state.json").filter_map do |path|
          [path, JSON.parse(File.read(path))]
        rescue JSON::ParserError
          nil
        end
      end

      def name(state)
        state['name'] || listed_name(state['sessionId'])
      end

      def listed_name(session_id)
        all_rows.find { |row| row['id'] == session_id.to_s[0, 8] }&.dig('name')
      end

      def age(state)
        seconds = Time.now - Time.iso8601(state['updatedAt'])
        return "#{(seconds / DAY).to_i}d" if seconds >= DAY
        return "#{(seconds / HOUR).to_i}h" if seconds >= HOUR

        "#{(seconds / 60).to_i}m"
      end

      def table(rows)
        index, name, age = widths(rows)
        pattern = "%-#{index}d  %-#{name}s  %-#{age}s  %s"
        rows.each_with_index.map do |(row_name, row_age, detail, _path), i|
          format(pattern, i + 1, row_name, row_age, detail)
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
        @all_rows ||= Loops::Agents.new.rows('--all')
      end
    end
  end
end
