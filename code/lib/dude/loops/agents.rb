require 'json'
require_relative '../dudes/claude/missing'
require_relative '../launch/child'

module Dude
  module Loops
    class Agents
      def rows(*flags)
        all = parsed(*flags)
        flags.include?('--all') ? all : all.select { |row| row['pid'] }
      end

      private

      def parsed(*flags)
        out = capture(*flags)
        JSON.parse(out)
      rescue JSON::ParserError
        raise Dudes::Claude::Missing, line(out)
      end

      def capture(*flags)
        Launch::Child.capture2(
          'claude', 'agents', *flags,
          '--json'
        ).first
      rescue Errno::ENOENT
        raise Dudes::Claude::Missing
      end

      def line(out)
        text = out.split.join(' ')
        text.empty? ? 'claude agents failed' : text
      end
    end
  end
end
