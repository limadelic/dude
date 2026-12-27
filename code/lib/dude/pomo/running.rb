require_relative 'state'
require_relative '../launch/child'

module Dude
  module Pomo
    class Running
      PROCESS = /timer\.sh|dude pomo timer/
      FIELDS = 'pid=,pgid=,command='

      def initialize(state: State.new, own: Process.getpgrp)
        @state = state
        @own = own
      end

      def stop
        pid = @state.locked_pid.to_i
        term(target(ps(pid))) if pid > 1
      end

      def target(line)
        pid, pgid, command = line.to_s.split(' ', 3)
        pid = pid.to_i
        return unless pid > 1 && PROCESS.match?(command.to_s)

        leader = pgid.to_i == pid && pid != @own
        leader ? -pid : pid
      end

      private

      def term(aim)
        Process.kill('TERM', aim) if aim
      rescue Errno::ESRCH
        nil
      end

      def ps(pid)
        Launch::Child.capture2('ps', '-p', pid.to_s, '-o', FIELDS).first
      end
    end
  end
end
