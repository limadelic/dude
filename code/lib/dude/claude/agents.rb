require_relative 'missing'
require_relative '../files'
require_relative '../shell'

module Dude
  module Claude
    class Agents
      def rows(*flags)
        all = parsed(*flags)
        flags.include?('--all') ? all : all.select { |row| row['pid'] }
      end

      private

      def parsed(*flags)
        out = capture(*flags)
        Files.data(out) || raise(Missing, line(out))
      end

      def capture(*flags)
        out, status = Shell.capture2('claude', 'agents', *flags, '--json')
        raise Missing unless status

        out
      end

      def line(out)
        text = out.split.join(' ')
        text.empty? ? 'claude agents failed' : text
      end
    end
  end
end
