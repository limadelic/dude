require_relative 'state'
require_relative 'phase'
require_relative 'quiet'

module Dude
  module Pomo
    class Timer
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

      def chain(phase)
        loop do
          @sleeper.call(phase.seconds)
          return @state.clear if Quiet.new(@clock.call).evening?

          phase = next_phase(phase)
        end
      end

      private

      def next_phase(phase)
        quiet = Quiet.new(@clock.call)
        nxt = phase.next
        rest(nxt, quiet) if quiet.lunch?
        write(nxt)
        nxt
      end

      def rest(phase, quiet)
        @state.write('paused', quiet.lunch_end, phase.round)
        @sleeper.call(quiet.lunch_end - @clock.call)
      end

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
        chain(take_over(writer))
      ensure
        exit!(0)
      end

      def detach
        Process.setsid
        silence
      end

      def take_over(writer)
        phase = Phase.first
        hold_lock
        write(phase)
        writer.close
        phase
      end

      def hold_lock
        $0 = NAME
        @state.lock(Process.pid)
      end

      def write(phase)
        @state.write(phase.label, @clock.call + phase.seconds, phase.round)
      end

      def silence
        STDIN.reopen(File::NULL)
        STDOUT.reopen(File::NULL, 'w')
        STDERR.reopen(File::NULL, 'w')
      end
    end
  end
end
