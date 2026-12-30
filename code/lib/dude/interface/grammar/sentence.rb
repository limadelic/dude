require_relative 'command_shapes'
require_relative '../../filters'
require_relative 'one_value'
require_relative 'sentence/alone'
require_relative 'sentence/sign'

module Dude
  module Interface
    module Grammar
      class Sentence
        include Filters
        include Commands
        include Sign

        SHAPES = CommandShapes.new
        FILTERS = {
          'all' => false, 'doms' => false, 'dons' => false,
          'ls' => false, 'solos' => false, 'idols' => false,
          'forks' => false,
          NAMED => true, 'solo' => true, 'idol' => true,
          'fork' => true, 'dom' => true, 'don' => true
        }

        LIST_ONLY = %w[doms dons]
        attr_reader :filters, :command, :words, :terms

        def self.starts?(words)
          word = words.first
          return false unless word
          return false if words.size == 1 && %w[dom don].include?(word)
          return true if known?(word) || set?(words)

          word.include?('*') || word.match?(MINUS)
        end

        def self.set?(words) = words.first == 'set' && words.size > 2

        def self.known?(word)
          FILTERS.key?(word) || SETS.key?(word) || SHAPES.command?(word)
        end

        def self.filter_words
          [*FILTERS.reject { _2 }.keys, *SETS.words, *named_words] * ' '
        end

        def self.named_words
          FILTERS.select { _2 }.keys.map { "#{_1} NAME".delete_prefix('@ ') }
        end

        def self.verbs = SHAPES.verbs.join(' ')

        def initialize(words)
          @filters, @command, @words = read(words)
          @terms = @filters.map { |text| term(text) }
          Alone.refuse(@terms, words)
        end

        def list_term = terms.find { |term| LIST_ONLY.include?(term.kind) }

        def list_only? = !list_term.nil?

        def every? = terms.any? { |term| term.kind == 'all' }

        def self.every?(words) = new(words).every?

        private

        def term(text)
          kind, name = text.delete_prefix('-').split(' ', 2)
          Filter.new(kind, name, text.start_with?('-'))
        end

        def read(words)
          return verb_first(words) if verb_start?(words)

          filters, rest = take_filters(words)
          return [filters, LIST, []] if rest.empty?
          return [filters, rest[0], rest[1..]] if command_form?(filters, rest)

          fallback(filters, rest)
        end

        def command_form?(filters, rest) =
          (SHAPES.whole?(rest) || Filters.rm?(filters, rest)) &&
            !(filters.any? && rest.first == 'cat')

        def fallback(filters, rest)
          return [[], 'usage', []] if usage?(filters, rest)

          [filters, MESSAGE, rest]
        end

        def usage?(filters, rest)
          SHAPES.command?(filters[-1]) || Sign.flag?(rest[0]) ||
            SHAPES.tail_started?(rest) || OneValue.new(rest).usage?
        end

        def verb_first(words)
          name, count = SHAPES.command_at(words)
          sets, rest = take_filters(words.drop(count + 1))
          own = words.slice(1, count)
          return [sets, name, own + rest] if SHAPES.tail_last?(name, own, rest)

          rest.empty? ? [sets, name, own] : [[], 'usage', []]
        end

        def take_filters(words, sets = [])
          return [sets, words] if words.empty? || command_tail?(words, sets)

          text, used = filter_at(words)
          return [sets, words] unless text

          take_filters(words.drop(used), sets + [text])
        end

        def verb_start?(words)
          SHAPES.command_at(words) && !set_first?(words)
        end

        def set_first?(words)
          words.size > 1 && plain?(words.first) &&
            (!filter_at(words.drop(1)).nil? || SHAPES.command?(words[1]))
        end

        def command_tail?(words, filters)
          return true if filters.any? && Sign.message?(words.first)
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

        def plain?(word) = FILTERS[word] == false || SETS.key?(word)
      end
    end
  end
end
