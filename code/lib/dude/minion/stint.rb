require 'time'
require_relative '../clock'
require_relative '../files'

module Dude
  class Minion
    class Stint
      def initialize(lines, minutes)
        @lines = lines
        @minutes = minutes
      end

      def late?
        left = seconds_left
        !left.nil? && left.to_i <= 0
      end

      def seconds_left
        start = job_start
        return if start.nil? || @minutes.nil?

        @minutes * 60 - (Clock.now - start)
      end

      def spare?(tool, id) = tool == 'Read' && free_read?(id)

      private

      def free_read?(id)
        return false unless late?

        first = reads_after(job_start + @minutes * 60).first
        first.nil? || first == id
      end

      def reads_after(up)
        rows.flat_map { |row| read_ids(row, up) }
      end

      def read_ids(row, up)
        return [] unless row.is_a?(Hash) && after?(row, up)

        blocks(row).select { read?(_1) }.map { _1['id'] }
      end

      def after?(row, up)
        at = stamp(row['timestamp'])
        !at.nil? && at >= up
      end

      def blocks(row)
        message = row['message']
        content = message['content'] if message.is_a?(Hash)
        content.is_a?(Array) ? content : []
      end

      def read?(block)
        block.is_a?(Hash) && block['type'] == 'tool_use' &&
          block['name'] == 'Read'
      end

      def rows
        @rows ||= @lines.map { Files.data(_1) }
      end

      def job_start
        rows.reduce(nil) { |start, row| next_start(start, row) }
      end

      def next_start(start, row)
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
    end
  end
end
