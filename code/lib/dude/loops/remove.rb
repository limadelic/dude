require_relative '../terminal'
require_relative '../helpers/power/attempt'
require_relative '../helpers/acts/message_command'
require_relative '../dudes/talk/message'
require_relative 'line'

module Dude
  module Loops
    class Remove
      def self.error = Error

      Error = Class.new(StandardError)

      def initialize(rows) = @rows = rows

      def call(numbers)
        rows = numbers.map { |number| row_for(number) }
        rows.map { |row| send_delete(row) }
      end

      private

      def row_for(number)
        row = number.is_a?(Integer) && number.positive? && @rows[number - 1]
        row || raise(Error, "no loop #{number}")
      end

      def send_delete(row)
        kind = nil
        sent = Helpers::Power::Attempt.call(row[0]) { kind = message(row).call }
        return false unless sent

        announce(row, kind)
        true
      end

      def announce(row, kind)
        text = "remove #{row[1]} #{Line.first(row[2])}"
        Terminal.puts Line.fit(
          Dude::Helpers::Acts::MessageCommand.sent(
            row[0], text,
            kind
          )
        )
      end

      def message(row)
        Dude::Dudes::Talk::Message.new(
          row[0],
          "run CronDelete with id #{row[3]}"
        )
      end
    end
  end
end
