require_relative 'state'
require_relative 'phase'
require_relative 'quiet'
require_relative 'old'
require_relative 'alert'

module Dude
  module Pomo
    class Timer
      NAME = 'dude pomo timer'.freeze

      def initialize(
        state: State.new, clock: -> { Time.now.to_i },
        sleeper: ->(secs) { sleep secs }, alert: Alert.new
      )
        @state = state
        @clock = clock
        @sleeper = sleeper
        @alert = alert
      end

      def on(phase = Phase.first, flags = [])
        Old.new(state: @state).stop
        start(phase)
        line = "pomo started: #{phase.minutes} min (#{phase.label})"
        puts [line, *flags].join(' ')
      end

      def chain(phase)
        loop do
          @sleeper.call(phase.seconds)
          return @state.clear unless finish(phase)

          phase = next_phase(phase)
        end
      end

      private

      def finish(phase)
        return false unless @state.active?

        @state.write('transitioning', 0, phase.round)
        @alert.ring(phase)
        @state.active? && !Quiet.new(@clock.call).evening?
      end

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

      def start(phase)
        reader, writer = IO.pipe
        Process.detach(fork { child(writer, phase) })
        writer.close
        reader.read
      end

      def child(writer, phase)
        detach
        chain(take_over(writer, phase))
      ensure
        exit!(0)
      end

      def detach
        Process.setsid
        silence
      end

      def take_over(writer, phase)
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
