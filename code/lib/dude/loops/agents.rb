require 'json'
require_relative '../dudes/claude/missing'
require_relative '../files'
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
      rescue Files.broken
        raise Dudes.missing, line(out)
      end

      def capture(*flags)
        out, status = capture2('claude', 'agents', *flags, '--json')
        raise Dudes.missing unless status

        out
      end

      def line(out)
        text = out.split.join(' ')
        text.empty? ? 'claude agents failed' : text
      end
    end
  end
end
