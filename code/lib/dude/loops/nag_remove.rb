require 'json'
require_relative '../files'

module Dude
  module Loops
    class NagRemove
      def self.error = Error

      Error = Class.new(StandardError)
      ATTACH = 'nags: %d waits on a prompt, attach to answer'
      FINISHED = { 'state' => 'done', 'tempo' => 'idle', 'detail' => '' }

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
        row ? row : raise(Error, "no nag #{number}")
      end

      def clear(path)
        state = JSON.parse(Files.read(path))
        Files.write(path, JSON.pretty_generate(state.merge(FINISHED)))
      end
    end
  end
end
