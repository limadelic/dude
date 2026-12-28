require_relative 'state'
require_relative 'step'
require_relative 'alert'
require_relative '../clock'

module Dude
  module Pomo
    class Chain
      def initialize(alert:, state: State.new, clock: Clock)
        @alert = alert
        @state = state
        @clock = clock
      end

      def run(phase)
        phase = follow(phase) while phase
        @state.clear
      end

      def write(phase)
        @state.write(phase.label, @clock.now.to_i + phase.seconds, phase.round)
      end

      private

      def follow(phase)
        @clock.pause(phase.seconds)
        advance(Step.new(phase, @clock.now.to_i)) if ring(phase)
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
        @clock.pause(step.pause - @clock.now.to_i)
      end
    end
  end
end
