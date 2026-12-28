require_relative '../terminal'
require_relative 'state'
require_relative 'phase'
require_relative 'running'
require_relative 'alert'
require_relative 'chain'
require_relative 'launcher'

module Dude
  module Pomo
    class Timer
      def initialize(
        state: State.new, alert: Alert.new,
        launcher: Launcher.new, out: Terminal.output,
        chain: Chain.new(alert: alert, state: state)
      )
        @state = state
        @launcher = launcher
        @out = out
        @chain = chain
      end

      def on(phase = Phase.first, flags = [])
        Running.new(state: @state).stop
        @launcher.start { |ready| work(phase, ready) }
        line = "pomo started: #{phase.minutes} min (#{phase.label})"
        @out.puts [line, *flags].join(' ')
      end

      private

      def work(phase, ready)
        @state.lock(Process.pid)
        @chain.write(phase)
        ready.call
        @chain.run(phase)
      end
    end
  end
end
