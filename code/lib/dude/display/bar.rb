require_relative 'bar_state'
require_relative 'bar_show'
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

      def initialize(pieces: BarState.new, switch: Switch.new(pieces))
        @pieces = pieces
        @switch = switch
      end

      def run(words)
        dispatch(words.map { BarState.name_of(_1) })
      end

      private

      def dispatch(words)
        return BarShow.new.run(words) if show?(words)
        return sort(words.drop(1)) if words.first == SORT
        return piece(*words) if words.size == 2 && SWITCHES.include?(words[1])
        return @switch.public_send(words.first) if switch?(words)

        refuse(words)
      end

      def refuse(words)
        bad = (words - @pieces.names - SWITCHES).first
        abort(bad && words.size < 3 ? "no piece named #{bad}" : USAGE)
      end

      def list
        puts "bar #{@switch.word}"
        @pieces.states.each do |name, on|
          puts "#{BarState.shown(name)} #{on ? 'on' : 'off'}"
        end
      end

      def piece(name, word)
        return abort "no piece named #{name}" unless @pieces.names.include? name
        return abort('bar.json is not valid JSON') unless @pieces.valid?

        @pieces.set(name, word == 'on')
        puts "#{BarState.shown(name)} is #{word}"
      end

      def sort(named)
        bad = (named - @pieces.names).first
        return abort("no piece named #{bad}") if bad
        return abort('bar.json is not valid JSON') unless @pieces.valid?

        @pieces.sort(named)
        list
      end

      def show?(words)
        words.empty? || (words.size == 1 && @pieces.names.include?(words.first))
      end

      def switch?(words) = words.size == 1 && SWITCHES.include?(words.first)
    end
  end
end
