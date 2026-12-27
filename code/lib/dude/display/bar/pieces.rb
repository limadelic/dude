module Dude
  module Display
    class Bar
      class Pieces
        def initialize(state, switch)
          @state = state
          @switch = switch
        end

        def set(name, word)
          check([name])
          @state.set(name, word == 'on')
          puts "#{BarState.shown(name)} is #{word}"
        end

        def sort(named)
          check(named)
          @state.sort(named)
          puts "bar #{@switch.word}"
          @state.states.each { |name, on| line(name, on) }
        end

        private

        def check(named)
          bad = (named - @state.names).first
          abort("no piece named #{bad}") if bad
          abort('bar.json is not valid JSON') unless @state.valid?
        end

        def line(name, on)
          puts "#{BarState.shown(name)} #{on ? 'on' : 'off'}"
        end
      end
    end
  end
end
