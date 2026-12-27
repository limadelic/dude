require 'json'
require_relative 'carry'
require_relative 'transcript'

module Dude
  module Loops
    class Schedule
      def initialize(carried, own, parent)
        @carried = carried
        @own = own
        @parent = parent
      end

      def call
        tasks = carry
        Transcript.new(@own).replay(tasks)
        Transcript.new(@parent).drop(tasks)
      end

      private

      def carry
        @carried.inject({}) { |tasks, line| track(tasks, line) }
      end

      def track(tasks, line)
        return Carry.new(line).tasks if Carry.carry?(line)
        return tasks unless line.include?('Cron')

        tasks.except(deleted_id(line))
      end

      def deleted_id(line)
        content = JSON.parse(line).dig('message', 'content')
        calls = Array(content).grep(Hash)
        calls.find { |item| item['name'] == 'CronDelete' }&.dig('input', 'id')
      rescue JSON::ParserError
        nil
      end
    end
  end
end
