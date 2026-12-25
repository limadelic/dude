require_relative 'pomo'
require_relative 'timer'

module Dude
  module Pomo
    class Command
      def run(word)
        return puts(Pomo.new.to_s) if word.nil?
        return Timer.new.on if word == 'on'

        abort "ERROR: pomo does not know #{word}\nUsage: dude pomo [on]"
      end
    end
  end
end
