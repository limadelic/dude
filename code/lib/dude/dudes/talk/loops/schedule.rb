require_relative 'carry'
require_relative 'transcript'

module Dude
  module Dudes
    module Talk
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

            Transcript.new([line]).drop(tasks)
          end
        end
      end
    end
  end
end
