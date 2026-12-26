require_relative 'state'
require_relative 'plan'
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

      def run(phase) = play([[:turn, phase]])

      def play(moves)
        @moves = moves.dup
        send(*@moves.shift) until @moves.empty?
      end

      def write(phase)
        @state.write(phase.label, @clock.call + phase.seconds, phase.round)
      end

      private

      def wait(secs) = @sleeper.call(secs)

      def check
        @moves = [[:clear]] unless @state.active?
      end

      def mark(round) = @state.write('transitioning', 0, round)

      def ring(phase) = @alert.ring(phase)

      def pause(till, round) = @state.write('paused', till, round)

      def rest(till) = @sleeper.call(till - @clock.call)

      def follow(phase)
        @moves = Plan.new(phase).after(@clock.call)
      end

      def turn(phase) = @moves = Plan.new(phase).turn

      def clear = @state.clear
    end
  end
end
