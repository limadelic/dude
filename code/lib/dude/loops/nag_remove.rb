require 'json'

module Dude
  module Loops
    class NagRemove
      Error = Class.new(StandardError)
      ATTACH = 'nags: %d waits on a prompt, attach to answer'

      def initialize(rows) = @rows = rows

      def call(numbers)
        picked = numbers.map { |number| [number, row_for(number)] }
        waiting, blocked = picked.partition { |_number, row| row[4] }
        blocked.each { |_number, row| clear(row[3]) }
        waiting.map { |number, _row| format(ATTACH, number) }
      end

      private

      def row_for(number)
        row = number.is_a?(Integer) && number.positive? && @rows[number - 1]
        row ? row : raise(Error, "nags error: no nag #{number}")
      end

      def clear(path)
        state = JSON.parse(File.read(path))
        File.write(
          path,
          JSON.pretty_generate(
            state.merge(
              'state' => 'done', 'tempo' => 'idle',
              'detail' => ''
            )
          )
        )
      end
    end
  end
end
