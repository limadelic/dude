require_relative 'bar_state'
require_relative 'bar_show'
require_relative 'bar/pieces'
require_relative 'bar/switch'

module Dude
  module Display
    class Bar
      SHOWN = StatusLine::SectionBuilder::PIECES.keys.map { BarState.shown(_1) }
      USAGE = <<~TEXT.chomp
        Usage: dude bar [on|off|PIECE|PIECE on|off|sort [PIECE...]]
        pieces: #{SHOWN.join(' ')}
      TEXT
      SWITCHES = %w[on off].freeze
      SORT = 'sort'
      WORDS = [*SHOWN, *SWITCHES, SORT].freeze

      def initialize(
        state: BarState.new, switch: Switch.new(state),
        pieces: Pieces.new(state, switch), show: BarShow.new
      )
        @state = state
        @switch = switch
        @pieces = pieces
        @show = show
      end

      def run(words)
        dispatch(words.map { BarState.name_of(_1) })
      end

      private

      def dispatch(words)
        return @show.run(words) if show?(words)
        return @pieces.sort(words.drop(1)) if words.first == SORT
        return @pieces.set(*words) if piece?(words)
        return @switch.public_send(words.first) if switch?(words)

        refuse(words)
      end

      def refuse(words)
        bad = (words - @state.names - SWITCHES).first
        abort(bad && words.size < 3 ? "no piece named #{bad}" : USAGE)
      end

      def show?(words)
        words.empty? || (words.size == 1 && @state.names.include?(words.first))
      end

      def piece?(words) = words.size == 2 && SWITCHES.include?(words[1])

      def switch?(words) = words.size == 1 && SWITCHES.include?(words.first)
    end
  end
end
