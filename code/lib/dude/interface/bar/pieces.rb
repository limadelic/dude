require_relative '../../terminal'

module Dude
  module Interface
    class Bar
      class Pieces
        def initialize(state, switch)
          @state = state
          @switch = switch
        end

        def set(word, value)
          names = State.expand(word)
          check(names)
          @switch.on if value == 'on' && !@switch.on?
          names.each { @state.set(_1, value == 'on') }
          Terminal.puts "#{State.shown(word)} is #{value}"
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
end
