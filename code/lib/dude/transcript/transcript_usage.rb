require 'json'
require 'time'
require_relative 'line_parser'

module Dude
  module Transcript
    class TranscriptUsage
      include LineParser

      def parse(line)
        parsed = parse_line(line)
        return nil unless parsed&.dig('message', 'usage')

        timestamp = time_of(parsed['timestamp'])
        return nil unless timestamp

        build_result(parsed, timestamp)
      end

      private

      def build_result(parsed, timestamp)
        {
          id: parsed.dig('message', 'id'),
          model: parsed.dig('message', 'model'),
          usage: parsed.dig('message', 'usage'),
          epoch: timestamp.to_i,
          session: parsed['sessionId']
        }
      end

      def time_of(timestamp_str)
        Time.iso8601(timestamp_str)
      rescue ArgumentError, TypeError
        nil
      end
    end
  end
end
