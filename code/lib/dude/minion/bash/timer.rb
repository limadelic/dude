require_relative '../../clock'
require_relative '../../shell'

module Dude
  class Minion
    module Bash
      class Timer
        Shell = Dude::Shell
        Clock = Dude::Clock
        TICK = 0.05
        GRACE = 0.5

        def initialize(secs, pid)
          @secs = secs.to_f
          @pid = pid.to_i
        end

        def call
          Shell.set_group
          wait
          finish if Shell.leader?(@pid)
        end

        private

        def wait
          finish_at = Clock.now + @secs
          Clock.pause(TICK) while Clock.now < finish_at && Shell.alive?(@pid)
        end

        def finish
          Shell.signal_group('TERM', @pid)
          Clock.pause(GRACE)
          Shell.signal_group('KILL', @pid)
        end
      end
    end
  end
end
