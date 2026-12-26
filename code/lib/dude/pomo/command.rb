require_relative 'phase'
require_relative 'timer'
require_relative 'alert'

module Dude
  module Pomo
    class Command
      FLAGS = %w[-sound -msg]
      USAGE = 'Usage: dude pomo [work|break|long break] [-sound] [-msg]'

      def run(words)
        flags = words.grep(/\A-/)
        check(flags)
        Timer.new(alert: alert(flags)).on(phase(words - flags), flags)
      end

      private

      def check(flags)
        unknown = (flags - FLAGS).first
        fail_with("pomo does not know #{unknown}") if unknown
      end

      def phase(names)
        label = names.empty? ? 'work' : names.join(' ')
        Phase.named(label) || fail_with("pomo does not know #{label}")
      end

      def alert(flags)
        Alert.new(sound: flags.none?('-sound'), msg: flags.none?('-msg'))
      end

      def fail_with(error)
        abort "ERROR: #{error}\n#{USAGE}"
      end
    end
  end
end
