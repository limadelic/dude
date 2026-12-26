require_relative 'state'
require_relative '../child'

module Dude
  module Pomo
    class Old
      PROCESS = /timer\.sh|dude pomo timer/

      def initialize(state: State.new)
        @state = state
      end

      def stop
        pid = @state.locked_pid.to_i
        return unless pid > 1

        pgid, command = ps(pid)
        return unless PROCESS.match?(command.to_s)

        term(pid, pgid.to_i)
      end

      private

      def ps(pid)
        out, = Child.capture2('ps', '-p', pid.to_s, '-o', 'pgid=,command=')
        out.split(' ', 2)
      end

      def term(pid, pgid)
        Process.kill('TERM', target(pid, pgid))
      rescue Errno::ESRCH
        nil
      end

      def target(pid, pgid)
        leader = pgid == pid && pid != Process.getpgrp
        leader ? -pid : pid
      end
    end
  end
end
