require_relative 'step'

module Dude
  module Pomo
    class Plan
      def initialize(phase)
        @phase = phase
      end

      def turn
        [
          [:wait, @phase.seconds], [:check], [:mark, @phase.round],
          [:ring, @phase], [:check], [:follow, @phase]
        ]
      end

      def after(now)
        step = Step.new(@phase, now)
        return [[:clear]] unless step.phase

        pause(step) + [[:write, step.phase]] + Plan.new(step.phase).turn
      end

      private

      def pause(step)
        return [] unless step.pause

        [[:pause, step.pause, step.phase.round], [:rest, step.pause]]
      end
    end
  end
end
