require_relative '../../files'

module Dude
  class Minion
    module Bash
      class Again
        SAME = 'same job as the minion that was stopped, cut it smaller'
        TIME_UP = /\A(PreToolUse:\S+ hook error: )?time is up:/

        def initialize(jobs)
          @jobs = jobs
        end

        def reason
          SAME if @jobs.any? { stopped?(_1) }
        end

        private

        def stopped?(lines) = lines.any? { refused?(_1) }

        def refused?(line)
          blocks(Files.data(line)).any? { refusal?(_1) }
        end

        def blocks(row)
          message = row['message'] if row.is_a?(Hash)
          content = message['content'] if message.is_a?(Hash)
          content.is_a?(Array) ? content : []
        end

        def refusal?(block)
          return false unless block.is_a?(Hash)
          return false unless block['type'] == 'tool_result'

          text = block['content']
          block['is_error'] == true && text.is_a?(String) &&
            TIME_UP.match?(text)
        end
      end
    end
  end
end
