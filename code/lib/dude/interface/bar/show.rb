require 'json'
require_relative '../../terminal'
require_relative '../../status_line/runner'
require_relative '../../status_line/bar_snapshot'
require_relative '../../claude/agents'
require_relative 'session'
require_relative 'state'
require_relative 'switch'

module Dude
  module Interface
    class Bar
      class Show
        include StatusLine
        Agents = Claude::Agents

        def initialize(
          state, snapshot: BarSnapshot,
          runner: Runner, input: Terminal, session: Session.new,
          switch: Switch.new(state)
        )
          @state, @snapshot, @runner = state, snapshot, runner
          @input, @session, @switch = input, session, switch
        end

        def run(words)
          return whole if words.empty?

          piece(words)
        end

        def named(name, *names)
          Terminal.abort "#{name} is off" unless live.include?(name)

          saved = @snapshot.read(@session.of(name))
          Terminal.abort missing(name) unless saved

          drawn = paint(with_sun(saved), names.empty? ? @state.enabled : names)
          say(drawn, names)
        end

        private

        def live = Agents.new.rows.map { |row| row['name'] }

        def whole
          input = @input.read
          return @runner.new(input).run unless input.strip.empty?

          Terminal.puts draw(@state.enabled)
        end

        def piece(names) = say(draw(names), names)

        def say(line, names)
          return Terminal.puts(line) unless names.any? && line.strip.empty?

          shown = names.map { State.shown(_1) }.join(' ')
          Terminal.puts "nothing to show for #{shown}"
        end

        def draw(names)
          saved = @snapshot.read(@session.id)
          Terminal.abort missing(@session.who) unless saved

          paint(saved, names)
        end

        def missing(who)
          return wait(who) if @switch.on?

          'the bar is off, put it on with: dude bar on'
        end

        def wait(who) = "no bar yet for #{who}, it comes after the next turn"

        def paint(saved, names)
          @runner.new(
            saved['input'], window: saved['window'],
            log: saved['log'], models: saved['models']
          ).draw(names)
        end

        def with_sun(saved)
          own = @snapshot.read(@session.id)
          return saved unless own

          input = JSON.parse(saved['input'])
          input['rate_limits'] = JSON.parse(own['input'])['rate_limits']
          saved.merge('input' => JSON.generate(input))
        end
      end
    end
  end
end
