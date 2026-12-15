require 'json'
require_relative 'carry'

module Dude
  module Loops
    class Transcript
      MARKER = /Cron|Scheduled recurring job/
      SCHEDULED = /Scheduled recurring job (\w+)/

      def initialize(path)
        @path = path
      end

      def replay(tasks)
        pending = {}
        File.foreach(@path) { |line| step(line, tasks, pending) }
        tasks
      end

      def drop(tasks)
        File.foreach(@path) do |line|
          deleted(line).each { |id| tasks.delete(id) }
        end
        tasks
      end

      private

      def step(line, tasks, pending)
        if line.include?(Carry::MARK)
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

        content = JSON.parse(line).dig('message', 'content')
        content.is_a?(Array) ? content.grep(Hash) : []
      rescue JSON::ParserError
        []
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
