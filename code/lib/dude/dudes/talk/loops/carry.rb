require 'json'
require_relative '../../../files'

module Dude
  module Dudes
    module Talk
      module Loops
        class Carry
          MARK = 'session_cron_carry'

          def self.carry?(line)
            line.include?(MARK) &&
              (Files.data(line) || {}).dig('attachment', 'type') == MARK
          end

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
  end
end
