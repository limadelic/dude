require_relative '../grammar/default_name'
require_relative '../grammar/name'
require_relative '../helpers'
require_relative '../helpers/targets'
require_relative '../status_line/runner'
require_relative '../status_line/bar_snapshot'
require_relative 'bar_state'

module Dude
  module Display
    class BarShow
      WAIT = 1

      def run(words)
        return whole if words.empty?

        piece(words.first)
      end

      private

      def whole
        input = piped
        return StatusLine::Runner.new(input).run unless input.strip.empty?

        puts draw(BarState.new.enabled)
      end

      def piece(name)
        line = draw([name])
        puts line.empty? ? "nothing to show for #{BarState.shown(name)}" : line
      end

      def draw(names)
        saved = StatusLine::BarSnapshot.read(id)
        abort "no bar yet for #{who}" unless saved

        StatusLine::Runner.new(
          saved['input'], window: saved['window'],
          log: saved['log'], models: saved['models']
        ).draw(names)
      end

      def piped
        return '' if $stdin.tty?
        return '' unless IO.select([$stdin], nil, nil, WAIT)

        $stdin.read
      end

      def id = ENV['CLAUDE_CODE_SESSION_ID'] || dude_id

      def dude_id
        targets = Helpers::Targets.new(
          Grammar::DefaultName::TARGET, Helpers.registry, takeover: false
        )
        targets.call.first&.id
      end

      def who = ENV['CLAUDE_CODE_SESSION_ID'] ? 'this session' : 'dude'
    end
  end
end
