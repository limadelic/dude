require_relative 'state'
require_relative 'step'
require_relative 'alert'
require_relative '../../clock'

module Dude
  module Interface
    module Pomo
      class Chain
        def initialize(alert:, state: State.new)
          @alert = alert
          @state = state
        end

        def run(phase)
          phase = follow(phase) while phase
          @state.clear
        end

        def write(phase)
          @state.write(phase.label, Clock.now.to_i + phase.seconds, phase.round)
        end

        private

        def follow(phase)
          Clock.pause(phase.seconds)
          advance(Step.new(phase, Clock.now.to_i)) if ring(phase)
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
          Clock.pause(step.pause - Clock.now.to_i)
        end
      end
    end
  end
end
