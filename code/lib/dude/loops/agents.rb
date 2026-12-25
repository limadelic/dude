require 'json'
require 'open3'
require_relative '../dudes/claude/missing'

module Dude
  module Loops
    class Agents
      def rows(*flags)
        out = capture(*flags)
        JSON.parse(out)
      rescue JSON::ParserError
        raise Dudes::Claude::Missing, line(out)
      end

      private

      def capture(*flags)
        Open3.capture2('claude', 'agents', *flags, '--json').first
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
