require_relative 'terminal'
require_relative 'bar/pieces'
require_relative 'bar/show'
require_relative 'bar/state'
require_relative 'bar/switch'
require_relative 'status_line/section_builder'

module Dude
  class Bar
    PIECES = StatusLine::SectionBuilder::PIECES

    def self.shown = SHOWN
    def self.sort = SORT
    def self.switches = SWITCHES

    SHOWN = PIECES.keys.map { State.shown(_1) }
    USAGE = <<~TEXT.chomp
      Usage: dude bar [on|off|PIECE...|PIECE on|off|sort [PIECE...]]
      pieces: #{SHOWN.join(' ')}
    TEXT
    SWITCHES = %w[on off].freeze
    SORT = 'sort'

    def self.piece?(word) = SHOWN.include?(State.shown(State.name_of(word)))
    def self.word?(word) = piece?(word) || [*SWITCHES, SORT].include?(word)

    def initialize(
      state: State.new, switch: Switch.new(state),
      pieces: Pieces.new(state, switch), show: Show.new(state)
    )
      @state = state
      @switch = switch
      @pieces = pieces
      @show = show
    end

    def run(words)
      dispatch(words.map { State.name_of(_1) })
    end

    def named(name, *words) = @show.named(name, *names_of(words))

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
      Terminal.abort(USAGE) unless bad && named_bad?(words, bad)
      Terminal.abort(State.no_piece(bad))
    end

    def named_bad?(words, bad)
      words.size < 3 || (words - [bad]).all? { @state.names.include?(_1) }
    end

    def names_of(words)
      names = words.map { State.name_of(_1) }
      bad = (names - @state.names).first
      Terminal.abort(State.no_piece(bad)) if bad
      names
    end

    def show?(words) = words.all? { @state.names.include?(_1) }

    def piece?(words) = words.size == 2 && SWITCHES.include?(words[1])

    def switch?(words) = words.size == 1 && SWITCHES.include?(words.first)
  end
end
