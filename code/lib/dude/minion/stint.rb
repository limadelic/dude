require 'json'
require 'time'
require_relative '../clock'

module Dude
  class Minion
    class Stint
      def initialize(lines, minutes, now = Clock.now)
        @lines = lines
        @minutes = minutes
        @now = now
      end

      def late?
        start = job_start
        !start.nil? && @now - start >= @minutes * 60
      end

      private

      def job_start
        @lines.reduce(nil) { |start, line| next_start(start, line) }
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
