require 'json'
require 'time'
require_relative '../clock'
require_relative '../env'
require_relative '../terminal'
require_relative '../files'
require_relative 'agents'
require_relative 'nag_remove'

module Dude
  module Loops
    class NagList
      DAY = 86_400
      HOUR = 3600

      def call(picked)
        table(picked)
      end

      def names(_registry)
        rows.map(&:first)
      end

      def clear(found, numbers)
        NagRemove.new(found).call(numbers).each { |line| Terminal.puts line }
        true
      rescue NagRemove::Error => e
        Terminal.warn e.message
        false
      end

      def rows
        nags.sort_by { |name, _age, _detail, path| [name.to_s, path] }
      end

      private

      def nags
        (blocked | waiting).map { |path| nag(path) }
      end

      def blocked
        job_states
          .select { |_path, state| state['state'] == 'blocked' }
          .map(&:first)
      end

      def waiting
        all_rows
          .select { |row| waiting?(row) }
          .map { |row| job_path(row['id']) }
      end

      def nag(path)
        state = read(path) || {}
        row = row_for(path)
        [
          state['name'] || row&.dig('name'), age(state, row),
          detail(state, row), path, waiting?(row)
        ]
      end

      def detail(state, row)
        return "#{row['waitingFor']}: #{state['needs']}" if waiting?(row)

        state['detail']
      end

      def age(state, row)
        seconds = Clock.now - since(state, row)
        return "#{(seconds / DAY).to_i}d" if seconds >= DAY
        return "#{(seconds / HOUR).to_i}h" if seconds >= HOUR

        "#{(seconds / 60).to_i}m"
      end

      def since(state, row)
        return Time.iso8601(state['updatedAt']) if state['updatedAt']

        Time.at(row['startedAt'] / 1000)
      end

      def waiting?(row)
        row&.dig('status') == 'waiting'
      end

      def row_for(path)
        all_rows.find { |row| row['id'] == File.basename(File.dirname(path)) }
      end

      def job_path(id)
        "#{Env.claude}/jobs/#{id}/state.json"
      end

      def job_states
        Files.glob("#{Env.claude}/jobs/*/state.json").filter_map do |path|
          state = read(path)
          [path, state] if state
        end
      end

      def read(path)
        text = Files.found(path)
        JSON.parse(text) if text
      rescue JSON::ParserError
        nil
      end

      def table(rows)
        index, name, age = widths(rows)
        pattern = "%-#{index}d  %-#{name}s  %-#{age}s  %s"
        rows.each_with_index.map do |(row_name, row_age, detail, *), i|
          format(pattern, i + 1, row_name, row_age, detail)
        end
      end

      def widths(rows)
        [
          rows.size.to_s.size,
          rows.map { |row| row[0].to_s.size }.max,
          rows.map { |row| row[1].size }.max
        ]
      end

      def all_rows
        @all_rows ||= Loops::Agents.new.rows('--all')
      end
    end
  end
end
