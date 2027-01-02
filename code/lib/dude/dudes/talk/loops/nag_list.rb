require 'json'
require 'time'
require_relative '../../../clock'
require_relative '../../../env'
require_relative '../../../terminal'
require_relative '../../../files'
require_relative '../../../claude/agents'
require_relative '../../../claude/job/state_file'
require_relative 'nag_remove'

module Dude
  module Dudes
    module Talk
      module Loops
        class NagList
          Agents = Claude::Agents
          StateFile = Claude::Job::StateFile

          Error = NagRemove::Error

          DAY = 86_400
          HOUR = 3600
          SUMMARY = 'If you need specific details from before compaction'

          def call(picked)
            table(picked)
          end

          def names(_registry)
            rows.map(&:first)
          end

          def clear(found, numbers)
            remove(found, numbers).each { Terminal.puts _1 }
            true
          rescue Error => e
            Terminal.warn e.message
            false
          end

          def rows
            nags.sort_by { |name, _age, _detail, path| [name.to_s, path] }
          end

          private

          def remove(found, numbers)
            NagRemove.new(found, table(found)).call(numbers)
          end

          def nags
            (blocked | waiting).map { |path| nag(path) }
          end

          def blocked
            job_states
              .select { |_path, state| blocked?(state) }
              .map(&:first)
          end

          def blocked?(state)
            state['state'] == 'blocked' && !summary?(state['detail'])
          end

          def summary?(text) = text.to_s.match?(/\ASummary:|#{SUMMARY}/)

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

          def waiting?(row) = row&.dig('status') == 'waiting'

          def row_for(path)
            all_rows.find do |row|
              row['id'] == File.basename(File.dirname(path))
            end
          end

          def job_path(id)
            StateFile.path(id)
          end

          def job_states
            StateFile.paths.filter_map do |path|
              state = read(path)
              [path, state] if state
            end
          end

          def read(path)
            Files.data(Files.found(path))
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
            @all_rows ||= Agents.new.rows('--all')
          end
        end
      end
    end
  end
end
