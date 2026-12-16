require 'json'

module Dude
  module Nags
    class Remove
      Error = Class.new(StandardError)

      def initialize(rows) = @rows = rows

      def call(numbers)
        paths = numbers.map { |number| path_for(number) }
        paths.each { |path| clear(path) }
      end

      private

      def path_for(number)
        row = number.positive? && @rows[number - 1]
        row ? row[3] : raise(Error, "nags error: no nag #{number}")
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
