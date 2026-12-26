require 'json'
require 'time'

module Dude
  class Minion
    class MinionClock
      LIMIT = 600

      def initialize(path, now = Time.now)
        @path = path
        @now = now
      end

      def late?
        start = job_start
        !start.nil? && @now - start >= LIMIT
      end

      private

      def job_start
        start = nil
        File.foreach(@path) { |line| start = next_start(start, line) }
        start
      end

      def next_start(start, line)
        row = parse(line)
        return start unless row.is_a?(Hash)

        start = nil if coordinator?(row)
        start || stamp(row['timestamp'])
      end

      def coordinator?(row)
        origin = row['origin']
        origin.is_a?(Hash) && origin['kind'] == 'coordinator'
      end

      def stamp(text)
        Time.iso8601(text) if text.is_a?(String)
      rescue ArgumentError
        nil
      end

      def parse(line)
        JSON.parse(line)
      rescue JSON::ParserError
        nil
      end
    end
  end
end
