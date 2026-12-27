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

        build_result(parsed)
      end

      private

      def build_result(parsed)
        {
          id: parsed.dig('message', 'id'),
          model: parsed.dig('message', 'model'),
          usage: parsed.dig('message', 'usage'),
          epoch: Time.iso8601(parsed['timestamp']).to_i,
          session: parsed['sessionId']
        }
      end
    end
  end
end
