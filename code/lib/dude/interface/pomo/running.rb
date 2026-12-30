require_relative 'state'
require_relative '../../shell'

module Dude
  module Interface
    module Pomo
      class Running
        PROCESS = /timer\.sh|dude pomo timer/
        FIELDS = 'pid=,pgid=,command='

        def initialize(state: State.new)
          @state = state
        end

        def stop
          pid = @state.locked_pid.to_i
          aim = target(ps(pid)) if pid > 1
          Shell.stop(aim) if aim
        end

        def target(line)
          pid, pgid, command = line.to_s.split(' ', 3)
          pid = pid.to_i
          return unless pid > 1 && PROCESS.match?(command.to_s)

          leader = pgid.to_i == pid && pid != Shell.group
          leader ? -pid : pid
        end

        private

        def ps(pid)
          Shell.capture2('ps', '-p', pid.to_s, '-o', FIELDS).first
        end
      end
    end
  end
end
