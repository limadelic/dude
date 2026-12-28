require_relative 'command_shapes'
require_relative '../filters'
require_relative 'one_value'

module Dude
  module Grammar
    def self.filters(...) = Sentence.filters(...)
    def self.sentence(...) = Sentence.new(...)
    def self.the_sentence = Sentence

    class Sentence
      def self.filters = FILTERS
      def self.minus = MINUS

      SHAPES = CommandShapes.new
      FILTERS = {
        'doms' => false, 'dons' => false,
        'ls' => false, 'solos' => false, 'idols' => false,
        'forks' => false,
        Filters::NAMED => true, 'solo' => true, 'idol' => true,
        'fork' => true, 'dom' => true, 'don' => true
      }

      MINUS = /\A-(?!-|h\z)/
      LIST_ONLY = %w[doms dons]
      Filter = Struct.new(:kind, :name, :minus) do
        def minus? = minus

        def plain = self.class.new(kind, name, false)
      end

      attr_reader :filters, :command, :words, :terms

      def self.starts?(words)
        word = words.first
        return false unless word
        return false if words.size == 1 && %w[dom don].include?(word)
        return true if known?(word) || edit?(words)

        word.include?('*') || word.match?(MINUS)
      end

      def self.edit?(words) = words.first == 'edit' && words.size > 2

      def self.known?(word)
        FILTERS.key?(word) || Filters::SETS.key?(word) || SHAPES.command?(word)
      end

      def self.filter_words
        [*FILTERS.reject { _2 }.keys, *Filters::SETS.words, *named_words] * ' '
      end

      def self.named_words
        FILTERS.select { _2 }.keys.map { "#{_1} NAME".delete_prefix('@ ') }
      end

      def self.verbs = SHAPES.verbs.join(' ')

      def initialize(words)
        @filters, @command, @words = read(words)
        @terms = @filters.map { |text| term(text) }
      end

      def list_term = terms.find { |term| LIST_ONLY.include?(term.kind) }

      def list_only? = !list_term.nil?

      private

      def term(text)
        kind, name = text.delete_prefix('-').split(' ', 2)
        Filter.new(kind, name, text.start_with?('-'))
      end

      def read(words)
        return verb_first(words) if verb_start?(words)

        filters, rest = take_filters(words)
        return [filters, Commands::LIST, []] if rest.empty?
        return [filters, rest.first, rest[1..]] if command_form?(filters, rest)

        fallback(filters, rest)
      end

      def command_form?(filters, rest) =
        (SHAPES.whole?(rest) || Filters.rm?(filters, rest)) &&
          !(filters.any? && rest.first == 'cat')

      def fallback(filters, rest)
        return [[], 'usage', []] if usage?(filters, rest)

        [filters, Commands::MESSAGE, rest]
      end

      def usage?(filters, rest)
        SHAPES.command?(filters[-1]) || rest[0].match?(MINUS) ||
          SHAPES.tail_started?(rest) || OneValue.new(rest).usage?
      end

      def verb_first(words)
        name, count = SHAPES.command_at(words)
        filters, rest = take_filters(words.drop(count + 1))
        own = words.slice(1, count)
        return [filters, name, own + rest] if SHAPES.tail_last?(name, own, rest)

        rest.empty? ? [filters, name, own] : [[], 'usage', []]
      end

      def take_filters(words, filters = [])
        return [filters, words] if words.empty? || command_tail?(words)

        text, used = filter_at(words)
        return [filters, words] unless text

        take_filters(words.drop(used), filters + [text])
      end

      def verb_start?(words)
        SHAPES.command_at(words) && !set_first?(words)
      end

      def set_first?(words)
        words.size > 1 && plain?(words.first) &&
          (!filter_at(words.drop(1)).nil? || SHAPES.command?(words[1]))
      end

      def command_tail?(words)
        return false unless SHAPES.whole?(words)

        words.size > 1 || !plain?(words.first)
      end

      def filter_at(words)
        word = words.first.delete_prefix('-')
        return [words.first, 1] if word.include?('*') || plain?(word)
        return ['-forks', 1] if words == %w[-fork]
        return unless FILTERS[word] && words[1]

        named_at(words)
      end

      def named_at(words)
        used = 1 + SHAPES.name_size(words.drop(1))
        [words.take(used).join(' '), used]
      end

      def plain?(word) = FILTERS[word] == false || Filters::SETS.key?(word)
    end
  end
end
