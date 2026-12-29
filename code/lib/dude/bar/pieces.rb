require_relative '../terminal'

module Dude
  class Bar
    class Pieces
      def initialize(state, switch)
        @state = state
        @switch = switch
      end

      def set(name, word)
        check([name])
        @switch.on if word == 'on' && !@switch.on?
        @state.set(name, word == 'on')
        Terminal.puts "#{State.shown(name)} is #{word}"
      end

      def sort(named)
        check(named)
        @state.sort(named)
        Terminal.puts "bar #{@switch.word}"
        @state.states.each { |name, on| line(name, on) }
      end

      private

      def check(named)
        bad = (named - @state.names).first
        Terminal.abort(State.no_piece(bad)) if bad
        Terminal.abort('bar.json is not valid JSON') unless @state.valid?
      end

      def line(name, on)
        Terminal.puts "#{State.shown(name)} #{on ? 'on' : 'off'}"
      end
    end
  end
end
