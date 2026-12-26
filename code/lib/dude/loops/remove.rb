require_relative '../helpers/attempt'
require_relative '../dudes/message'

module Dude
  module Loops
    class Remove
      Error = Class.new(StandardError)

      def initialize(rows) = @rows = rows

      def call(numbers)
        rows = numbers.map { |number| row_for(number) }
        rows.map { |row| send_cron_delete(row) }
      end

      private

      def row_for(number)
        row = number.is_a?(Integer) && number.positive? && @rows[number - 1]
        row || raise(Error, "loops error: no loop #{number}")
      end

      def send_cron_delete(row)
        sent = Dude::Helpers::Attempt.call(row[0]) { message(row).call }
        return false unless sent

        puts "sent to #{row[0]}: remove #{row[1]} #{row[2]}"
        true
      end

      def message(row)
        Dude::Dudes::Message.new(row[0], "run CronDelete with id #{row[3]}")
      end
    end
  end
end
