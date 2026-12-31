require_relative 'human'
require_relative 'interval'
require_relative 'plain'
require_relative 'stop'

module Dude
  module Dudes
    module Talk
      module Loops
        class Guard
          TOOLS = %w[CronCreate CronDelete ScheduleWakeup].freeze
          AUTONOMOUS = '<<autonomous-loop'.freeze
          LOOP = '/loop '.freeze
          REFUSAL = 'only the human changes a loop, in their own words'.freeze

          def initialize(data, human)
            @data = data
            @input = data['tool_input'] || {}
            @human = human
          end

          def reason
            return unless TOOLS.include?(tool)

            REFUSAL unless allowed?
          end

          private

          def allowed?
            return false unless found
            return bare_loop? if raw_prompt.start_with?(AUTONOMOUS)
            return stopping? if stop?

            from_loop? || from_text?
          end

          def found
            @found = @human.last unless defined?(@found)
            @found
          end

          def tool = @data['tool_name']

          def raw_prompt = @input['prompt'].to_s

          def prompt = raw_prompt.delete_prefix(LOOP).strip

          def prompt? = !prompt.empty?

          def stop?
            return true if tool == 'CronDelete'

            tool == 'ScheduleWakeup' && @input['stop'] == true
          end

          def stopping?
            kind, text = found[:last]
            kind == :loop || Stop.order?(text.to_s)
          end

          def from_loop?
            args = found[:loop].to_s
            return false unless prompt? && args.include?(prompt)

            Interval.rest?(args.sub(prompt, '').strip)
          end

          def from_text? = prompt? && Plain.new(found[:plain]).carries?(prompt)

          def bare_loop? = found.key?(:loop) && Interval.rest?(found[:loop])
        end
      end
    end
  end
end
