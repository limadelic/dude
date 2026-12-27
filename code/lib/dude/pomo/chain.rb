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
        phase = follow(phase) while phase
        @state.clear
      end

      def write(phase)
        @state.write(phase.label, @clock.call + phase.seconds, phase.round)
      end

      private

      def follow(phase)
        @sleeper.call(phase.seconds)
        advance(Step.new(phase, @clock.call)) if ring(phase)
      end

      def ring(phase)
        return unless @state.active?

        @state.write('transitioning', 0, phase.round)
        @alert.ring(phase)
        @state.active?
      end

      def advance(step)
        return unless step.phase

        pause(step) if step.pause
        write(step.phase)
        step.phase
      end

      def pause(step)
        @state.write('paused', step.pause, step.phase.round)
        @sleeper.call(step.pause - @clock.call)
      end
    end
  end
end
