require_relative '../../../files'
require_relative 'carry'

module Dude
  module Dudes
    module Talk
      module Loops
        class Transcript
          MARKER = /Cron|Scheduled recurring job/
          SCHEDULED = /Scheduled recurring job (\w+)/

          def initialize(lines)
            @lines = lines
          end

          def replay(tasks)
            pending = {}
            @lines.each { |line| step(line, tasks, pending) }
            tasks
          end

          def drop(tasks)
            @lines.each do |line|
              deleted(line).each { |id| tasks.delete(id) }
            end
            tasks
          end

          private

          def step(line, tasks, pending)
            if Carry.carry?(line)
              tasks.replace(Carry.new(line).tasks)
            else
              items(line).each { |item| apply(item, tasks, pending) }
            end
          end

          def deleted(line)
            items(line)
              .select { |item| item['name'] == 'CronDelete' }
              .map { |item| item.dig('input', 'id') }
          end

          def items(line)
            return [] unless line.match?(MARKER)

            content = (Files.data(line) || {}).dig('message', 'content')
            content.is_a?(Array) ? content.grep(Hash) : []
          end

          def apply(item, tasks, pending)
            case item['type']
            when 'tool_use' then use(item, tasks, pending)
            when 'tool_result' then result(item, tasks, pending)
            end
          end

          def use(item, tasks, pending)
            case item['name']
            when 'CronCreate' then create(item, pending)
            when 'CronDelete' then tasks.delete(item.dig('input', 'id'))
            end
          end

          def create(item, pending)
            pending[item['id']] = item['input'].slice('cron', 'prompt')
          end

          def result(item, tasks, pending)
            task = pending.delete(item['tool_use_id'])
            id = item['content'].to_s[SCHEDULED, 1]
            tasks[id] = task if task && id
          end
        end
      end
    end
  end
end
