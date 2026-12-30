require 'json'
require 'time'
require_relative 'line_parser'

module Dude
  module Usage
    module Log
      class Entry
        include LineParser

        def parse(line)
          parsed = parse_line(line)
          return nil unless parsed&.dig('message', 'usage')

          epoch = parse_epoch(parsed['timestamp'])
          return nil unless epoch

          build_result(parsed, epoch)
        end

        private

        def build_result(parsed, epoch)
          {
            id: parsed.dig('message', 'id'),
            model: parsed.dig('message', 'model'),
            usage: parsed.dig('message', 'usage'),
            epoch: epoch
          }
        end

        def parse_epoch(timestamp_str)
          Time.iso8601(timestamp_str).to_i
        rescue ArgumentError, TypeError
          nil
        end
      end
    end
  end
end
