require_relative '../../terminal'
require_relative '../../shell'
require_relative 'state'
require_relative 'phase'
require_relative 'running'
require_relative 'alert'
require_relative 'chain'
require_relative 'launcher'

module Dude
  module Interface
    module Pomo
      class Timer
        def initialize(
          state: State.new, alert: Alert.new,
          launcher: Launcher.new,
          chain: Chain.new(alert: alert, state: state)
        )
          @state = state
          @launcher = launcher
          @chain = chain
        end

        def on(phase = Phase.first, flags = [])
          Running.new(state: @state).stop
          @launcher.start { |ready| work(phase, ready) }
          line = "pomo started: #{phase.minutes} min (#{phase.label})"
          Terminal.puts [line, *flags].join(' ')
        end

        private

        def work(phase, ready)
          @state.lock(Shell.pid)
          @chain.write(phase)
          ready.call
          @chain.run(phase)
        end
      end
    end
  end
end
