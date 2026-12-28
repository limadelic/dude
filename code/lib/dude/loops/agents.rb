require 'json'
require_relative '../dudes/claude/missing'
require_relative '../shell'

module Dude
  module Loops
    def self.agents(...) = Agents.new(...)

    class Agents
      include Shell

      def rows(*flags)
        all = parsed(*flags)
        flags.include?('--all') ? all : all.select { |row| row['pid'] }
      end

      private

      def parsed(*flags)
        out = capture(*flags)
        JSON.parse(out)
      rescue JSON::ParserError
        raise Dudes.missing, line(out)
      end

      def capture(*flags)
        capture2(
          'claude', 'agents', *flags,
          '--json'
        ).first
      rescue Errno::ENOENT
        raise Dudes.missing
      end

      def line(out)
        text = out.split.join(' ')
        text.empty? ? 'claude agents failed' : text
      end
    end
  end
end
