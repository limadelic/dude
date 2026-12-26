require_relative 'state'
require_relative 'step'
require_relative 'alert'

module Dude
  module Pomo
    class Chain
      def initialize(
        alert:, state: State.new, clock: -> { Time.now.to_i },
        sleeper: ->(secs) { sleep secs }
      )
        @alert = alert
        @state = state
        @clock = clock
        @sleeper = sleeper
      end

      def run(phase)
        loop do
          phase = turn(phase)
          return @state.clear unless phase
        end
      end

      def write(phase)
        @state.write(phase.label, @clock.call + phase.seconds, phase.round)
      end

      private

      def turn(phase)
        @sleeper.call(phase.seconds)
        return unless @state.active?

        @state.write('transitioning', 0, phase.round)
        @alert.ring(phase)
        follow(Step.new(phase, @clock.call)) if @state.active?
      end

      def follow(step)
        nxt = step.phase
        return unless nxt

        rest(step, nxt) if step.pause
        write(nxt)
        nxt
      end

      def rest(step, nxt)
        @state.write('paused', step.pause, nxt.round)
        @sleeper.call(step.pause - @clock.call)
      end
    end
  end
end
