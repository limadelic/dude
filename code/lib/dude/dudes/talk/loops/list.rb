require_relative '../../../terminal'
require_relative '../../../claude/agents'
require_relative '../../../claude/jobs'
require_relative 'line'
require_relative 'period'
require_relative 'remove'
require_relative 'schedule'

module Dude
  module Dudes
    module Talk
      module Loops
        class List
          Agents = Claude::Agents
          Jobs = Claude::Jobs

          Error = Remove::Error

          def initialize(
            jobs = Jobs.new, agents = Agents.new, line = Line, remove = Remove
          )
            @jobs = jobs
            @agents = agents
            @line = line
            @remove = remove
          end

          def call(picked = rows)
            table(picked)
          end

          def names(_registry)
            rows.map(&:first)
          end

          def clear(found, numbers)
            !@remove.new(found).call(numbers).include?(false)
          rescue Error => e
            Terminal.warn e.message
            false
          end

          def rows
            found = live_loops.flat_map { |dir, state| rows_for(dir, state) }
            found.sort_by do |name, _text, _prompt, id, _session|
              [name.to_s, id]
            end
          end

          private

          def live_loops
            @jobs.states.select do |_dir, state|
              cron?(state) && live?(id(state))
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
            session = state['resumeSessionId'] || state['sessionId']
            own = @jobs.transcript(session)
            parent = @jobs.transcript(state['forkParentSessionId'])
            Schedule.new(@jobs.carry(dir), own, parent)
              .call
              .uniq { |_id, task| task.values_at('cron', 'prompt') }
          end

          def name(state)
            state['name'] || listed_name(id(state))
          end

          def listed_name(job_id)
            all_rows.find { |row| row['id'] == job_id }&.dig('name')
          end

          def period(task)
            Period.new(task['cron']).to_s
          end

          def table(rows)
            index, name, period = widths(rows)
            pattern = "%-#{index}d  %-#{name}s  %-#{period}s  %s"
            rows.each_with_index.map do |(label, text, prompt, *), i|
              @line.fit(
                format(pattern, i + 1, label, text, @line.first(prompt))
              )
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
            @all_rows ||= @agents.rows('--all')
          end

          def live_rows
            @live_rows ||= @agents.rows
          end
        end
      end
    end
  end
end
