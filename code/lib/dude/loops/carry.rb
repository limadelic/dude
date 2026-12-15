require 'json'

module Dude
  module Loops
    class Carry
      MARK = 'session_cron_carry'

      def initialize(line)
        @line = line
      end

      def tasks
        Array(JSON.parse(@line).dig('attachment', 'tasks')).to_h do |task|
          [task['id'], task.slice('cron', 'prompt')]
        end
      end
    end
  end
end
