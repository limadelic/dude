module Dude
  module Loops
    class Remove
      Error = Class.new(StandardError)
      TEXT = "run CronDelete with id %s. Answer only ."

      def initialize(rows)
        @rows = rows
      end

      def call(numbers)
        picks = numbers.map { |number| [number, row_for(number)] }
        picks.map { |number, row| send_delete(number, row) }
      end

      private

      def row_for(number)
        row = number.positive? ? @rows[number - 1] : nil
        raise Error, "loops error: no loop #{number}" unless row && row[3]

        row
      end

      def send_delete(number, row)
        text = format(TEXT, row[3])
        return "sent #{number}  #{row[0]}  #{row[2]}" if deliver(row[0], text)

        raise Error, "loops error: azor failed for #{number}"

        "sent #{number}  #{row[0]}  #{row[2]}"
      end

      def deliver(session_name, text)
        system("zsh", "-ic", 'azor "$1" "$2"', "azor", session_name, text)
      end
    end
  end
end
