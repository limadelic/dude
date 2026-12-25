require_relative 'state'

module Dude
  module Pomo
    class Timer
      WORK = 1500
      NAME = 'dude pomo timer'.freeze
      PROCESS = /timer\.sh|dude pomo timer/

      def initialize(
        state: State.new, clock: -> { Time.now.to_i },
        sleeper: ->(secs) { sleep secs }
      )
        @state = state
        @clock = clock
        @sleeper = sleeper
      end

      def on
        return puts('pomo already running') if running?

        start
        puts 'pomo started: 25 min (work)'
      end

      private

      def running?
        pid = @state.locked_pid.to_i
        pid.positive? && pomo?(pid)
      end

      def pomo?(pid)
        command = IO.popen(
          ['ps', '-p', pid.to_s, '-o', 'command='], err: File::NULL, &:read
        )
        PROCESS.match?(command)
      end

      def start
        reader, writer = IO.pipe
        Process.detach(fork { child(writer) })
        writer.close
        reader.read
      end

      def child(writer)
        detach
        take_over(writer)
        wait_phase
      ensure
        exit!(0)
      end

      def detach
        Process.setsid
        silence
      end

      def take_over(writer)
        hold_lock
        writer.close
      end

      def hold_lock
        $0 = NAME
        @state.lock(Process.pid)
        @state.write('work', @clock.call + WORK, 1)
      end

      def wait_phase
        @sleeper.call(WORK)
        @state.clear
      end

      def silence
        STDIN.reopen(File::NULL)
        STDOUT.reopen(File::NULL, 'w')
        STDERR.reopen(File::NULL, 'w')
      end
    end
  end
end
