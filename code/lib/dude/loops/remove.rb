require_relative '../silo/message'

module Dude
  module Loops
    class Remove
      Error = Class.new(StandardError)

      def initialize(rows) = @rows = rows

      def call(numbers)
        rows = numbers.map { |number| row_for(number) }
        rows.each { |row| send_cron_delete(row) }
      end

      private

      def row_for(number)
        row = number.positive? && @rows[number - 1]
        row || raise(Error, "loops error: no loop #{number}")
      end

      def send_cron_delete(row)
        Dude::Silo::Message.new(row[0], "run CronDelete with id #{row[3]}").call
      end
    end
  end
end
