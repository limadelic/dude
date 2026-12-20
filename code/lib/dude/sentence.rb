require_relative 'command_shapes'

module Dude
  class Sentence
    SHAPES = CommandShapes.new
    FILTERS = {
      'doms' => false,
      'silos' => false, 'cores' => false, 'solos' => false, 'idols' => false,
      'forks' => false, 'nags' => false, 'loops' => false, 'color' => false,
      'silo' => true, 'core' => true, 'solo' => true, 'idol' => true,
      'fork' => true, 'dom' => true, 'don' => true
    }

    MINUS = /\A-(?!-|h\z)/
    Filter = Struct.new(:kind, :name, :minus) do
      def minus? = minus

      def plain = self.class.new(kind, name, false)
    end

    attr_reader :filters, :command, :words, :terms

    def self.starts?(words)
      word = words.first
      return false unless word
      return false if words.size == 1 && %w[dom don].include?(word)
      return true if FILTERS.key?(word) || CommandShapes::COMMANDS.key?(word)

      word.include?('*') || word.match?(MINUS)
    end

    def self.filter_words
      FILTERS.map { |text, takes| takes ? "#{text} NAME" : text }.join(' ')
    end

    def self.command_words = CommandShapes::COMMANDS.keys.join(' ')

    def initialize(words)
      @filters, @command, @words = read(words)
      @terms = @filters.map { |text| term(text) }
    end

    private

    def term(text)
      kind, name = text.delete_prefix('-').split(' ', 2)
      Filter.new(kind, name, text.start_with?('-'))
    end

    def read(words)
      return command_first(words) if SHAPES.command_at(words)

      filters, rest = take_filters(words)
      return [filters, 'list', []] if rest.empty?
      return [filters, rest.first, rest.drop(1)] if SHAPES.whole_command?(rest)

      usage?(filters, rest) ? [[], 'usage', []] : [filters, 'message', rest]
    end

    def usage?(filters, rest)
      filters[-1] == 'color' || rest[0].match?(MINUS) || new_solo_color?(rest)
    end

    def new_solo_color?(words)
      return false unless words.take(2) == %w[new solo]

      words[2 + SHAPES.name_size(words.drop(2))] == 'color'
    end

    def command_first(words)
      name, count = SHAPES.command_at(words)
      filters, rest = take_filters(words.drop(count + 1))
      solo = words.slice(1, count)
      return [filters, name, solo + rest] if color_last?(name, solo, rest)

      rest.empty? ? [filters, name, solo] : [[], 'usage', []]
    end

    def color_last?(name, solo, rest)
      name == 'new' && plain_solo?(solo) && color?(rest)
    end

    def plain_solo?(solo)
      solo.first == 'solo' && solo.size == 1 + SHAPES.name_size(solo.drop(1))
    end

    def color?(words) = words.first == 'color' && SHAPES.whole_command?(words)

    def take_filters(words, filters = [])
      return [filters, words] if words.empty? || SHAPES.whole_command?(words)

      text, used = filter_at(words)
      return [filters, words] unless text

      take_filters(words.drop(used), filters + [text])
    end

    def filter_at(words)
      word = words.first.delete_prefix('-')
      return [words.first, 1] if word.include?('*') || FILTERS[word] == false
      return unless FILTERS[word] && words[1]

      used = 1 + SHAPES.name_size(words.drop(1))
      [words.take(used).join(' '), used]
    end
  end
end
