require 'json'

module Dude
  module Loops
    class Carry
      MARK = 'session_cron_carry'

      def self.carry?(line)
        line.include?(MARK) &&
          JSON.parse(line).dig('attachment', 'type') == MARK
      rescue JSON::ParserError
        false
      end

      def initialize(line)
        @line = line
      end

      def tasks
        Array(JSON.parse(@line).dig('attachment', 'tasks')).to_h do |task|
          [task['id'], task.slice('cron', 'prompt', 'recurring', 'createdAt')]
        end
      end
    end
  end
end
