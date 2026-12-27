require_relative '../../status_line/runner'
require_relative '../../status_line/bar_snapshot'
require_relative 'input'
require_relative 'session'
require_relative 'state'

module Dude
  module Display
    class Bar
      class Show
        def initialize(
          state, snapshot: StatusLine::BarSnapshot,
          runner: StatusLine::Runner, input: Input.new, session: Session.new
        )
          @state = state
          @snapshot = snapshot
          @runner = runner
          @input = input
          @session = session
        end

        def run(words)
          return whole if words.empty?

          piece(words.first)
        end

        private

        def whole
          input = @input.read
          return @runner.new(input).run unless input.strip.empty?

          puts draw(@state.enabled)
        end

        def piece(name)
          line = draw([name])
          puts line.empty? ? "nothing to show for #{State.shown(name)}" : line
        end

        def draw(names)
          saved = @snapshot.read(@session.id)
          abort "no bar yet for #{@session.who}" unless saved

          @runner.new(
            saved['input'], window: saved['window'],
            log: saved['log'], models: saved['models']
          ).draw(names)
        end
      end
    end
  end
end
