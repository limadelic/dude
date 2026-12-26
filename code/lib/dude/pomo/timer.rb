require_relative 'state'
require_relative 'phase'
require_relative 'old'
require_relative 'alert'
require_relative 'chain'

module Dude
  module Pomo
    class Timer
      NAME = 'dude pomo timer'.freeze

      def initialize(
        state: State.new, alert: Alert.new,
        chain: Chain.new(alert: alert, state: state)
      )
        @state = state
        @chain = chain
      end

      def on(phase = Phase.first, flags = [])
        Old.new(state: @state).stop
        start(phase)
        line = "pomo started: #{phase.minutes} min (#{phase.label})"
        puts [line, *flags].join(' ')
      end

      private

      def start(phase)
        reader, writer = IO.pipe
        Process.detach(fork { child(writer, phase) })
        writer.close
        reader.read
      end

      def child(writer, phase)
        detach
        @chain.run(take_over(writer, phase))
      ensure
        exit!(0)
      end

      def detach
        Process.setsid
        silence
      end

      def take_over(writer, phase)
        hold_lock
        @chain.write(phase)
        writer.close
        phase
      end

      def hold_lock
        $0 = NAME
        @state.lock(Process.pid)
      end

      def silence
        STDIN.reopen(File::NULL)
        STDOUT.reopen(File::NULL, 'w')
        STDERR.reopen(File::NULL, 'w')
      end
    end
  end
end
