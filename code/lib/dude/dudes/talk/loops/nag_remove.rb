require_relative 'attach'
require_relative '../../../claude/job/state_file'

module Dude
  module Dudes
    module Talk
      module Loops
        class NagRemove
          StateFile = Claude::Job::StateFile
          include Attach

          Error = Class.new(StandardError)
          ATTACH = "nags: %d #{TEXT}"
          FINISHED = { 'state' => 'done', 'tempo' => 'idle', 'detail' => '' }

          def initialize(rows, lines)
            @rows = rows
            @lines = lines
          end

          def call(numbers)
            picked = numbers.uniq.map { |number| [number, row_for(number)] }
            picked.map { |number, row| cut(number, row) }
          end

          private

          def cut(number, row)
            return format(ATTACH, number) if row[4]

            clear(row[3])
            @lines[number - 1]
          end

          def row_for(number)
            row = number.is_a?(Integer) && number.positive? && @rows[number - 1]
            row ? row : raise(Error, "no nag #{number}")
          end

          def clear(path)
            StateFile.new(path).merge(FINISHED)
          end
        end
      end
    end
  end
end
