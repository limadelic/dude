require_relative 'order'
require_relative 'interval'
require_relative 'saying'

module Dude
  module Dudes
    module Talk
      module Loops
        class Guard
          LOOP = Saying::LOOP
          TOOLS = %w[CronCreate CronDelete ScheduleWakeup].freeze
          WORD = /\bloops?\b/i
          MARKS = %w[<<autonomous-loop>> <<autonomous-loop-dynamic>>].freeze
          TIME = /\A\d+[smhd]?(?:\s+|\z)/
          REFUSAL = 'only the human changes a loop, ' \
                    'they type /loop or dude loops rm N'.freeze

          def self.named?(found) = WORD.match?(found.to_h[:last].to_s)

          def initialize(data, human)
            @data = data
            @input = data['tool_input'] || {}
            @human = human
          end

          def reason
            return unless TOOLS.include?(tool)
            return if one_time?

            REFUSAL unless allowed?
          end

          private

          def one_time? = tool == 'CronCreate' && @input['recurring'] == false

          def allowed?
            found = @human.last.to_h
            return stop_ok?(found) if stop?
            return marked?(found) if MARKS.include?(raw_prompt)

            repeat?(found) || made?(found)
          end

          def marked?(found)
            return bare?(found) if tool == 'ScheduleWakeup'

            bare?(found, :last_loop)
          end

          def stop_ok?(found) = self.class.named?(found) || ordered?(found)

          def ordered?(found)
            tool == 'CronDelete' &&
              Order.includes?(found[:peer].to_s, @input['id'])
          end

          def bare?(found, key = :loop)
            found.key?(key) && Interval.rest?(found[key])
          end

          def repeat?(found)
            args = found[:loop].to_s
            return false unless tool == 'ScheduleWakeup' && !prompt.empty?

            args.include?(prompt) && Interval.rest?(args.sub(prompt, '').strip)
          end

          def made?(found)
            !text.empty? && self.class.named?(found) &&
              found[:last].to_s.include?(text)
          end

          def stop?
            return true if tool == 'CronDelete'

            tool == 'ScheduleWakeup' && @input['stop'] == true
          end

          def tool = @data['tool_name']

          def raw_prompt = @input['prompt'].to_s

          def prompt = raw_prompt.delete_prefix(LOOP).strip

          def text = prompt.sub(TIME, '')
        end
      end
    end
  end
end
