require 'json'

module Dude
  module Loops
    class Remove
      Error = Class.new(StandardError)
      MESSAGE = "dude loops rm: run CronDelete with id %s. Answer only '.'"

      def initialize(rows)
        @rows = rows
      end

      def call(numbers)
        picks = numbers.map { |number| pick(number) }
        picks.map { |number, row, socket| send_delete(number, row, socket) }
      end

      private

      def pick(number)
        row = row_for(number)
        socket = socket_for(row[4])
        raise Error, "loops error: no socket for #{number}" unless socket

        [number, row, socket]
      end

      def row_for(number)
        row = number.positive? ? @rows[number - 1] : nil
        raise Error, "loops error: no loop #{number}" unless row && row[3]

        row
      end

      def socket_for(session)
        state = sessions.find { |row| row['sessionId'] == session }
        path = state&.dig('messagingSocketPath').to_s
        path if File.exist?(path)
      end

      def sessions
        files = Dir.glob("#{Dir.home}/.claude/sessions/*.json")
        files.map { |file| JSON.parse(File.read(file)) }
      end

      def send_delete(number, row, socket)
        deliver(socket, format(MESSAGE, row[3]))
        "sent #{number}  #{row[0]}  #{row[2]}"
      end

      def deliver(socket_path, text)
        raise NotImplementedError, socket_path
      end
    end
  end
end
