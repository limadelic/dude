require_relative 'phase'
require_relative 'timer'

module Dude
  module Pomo
    class Command
      def run(words)
        label = words.empty? ? 'work' : words.join(' ')
        phase = Phase.named(label)
        return Timer.new.on(phase) if phase

        abort "ERROR: pomo does not know #{label}\n" \
          'Usage: dude pomo [work|break|long break]'
      end
    end
  end
end
