module Dude
  class Sentence
    COLORS = %w[red blue green yellow purple orange pink cyan default]
    NUMBER = /\A\d+\z/
    FILTERS = {
      'silos' => false, 'cores' => false, 'solos' => false, 'idols' => false,
      'forks' => false, 'nags' => false, 'loops' => false, 'color' => false,
      'silo' => true, 'core' => true, 'solo' => true, 'idol' => true,
      'fork' => true, 'dom' => true
    }
    COMMANDS = {
      'on' => [[]], 'off' => [[]], 'sort' => [[]], 'eli' => [[]], '-rm' => [[]],
      'rm' => [[:numbers]], 'color' => [[:color]], 'move' => [[:name]],
      'new' => [['solo', :name], ['fork', :name], ['dom', :name, :name]]
    }

    attr_reader :filters, :command, :words

    def initialize(words)
      @filters, @command, @words = read(words)
    end

    private

    def read(words)
      return command_first(words) if command_at(words)

      filters, rest = take_filters(words)
      return [filters, 'list', []] if rest.empty?
      return [filters, rest.first, rest.drop(1)] if whole_command?(rest)

      [filters, 'message', rest]
    end

    def command_first(words)
      name, count = command_at(words)
      filters, leftover = take_filters(words.drop(count + 1))
      return [[], 'usage', []] unless leftover.empty?

      [filters, name, words.slice(1, count)]
    end

    def take_filters(words, filters = [])
      return [filters, words] if words.empty? || whole_command?(words)

      text, used = filter_at(words)
      return [filters, words] unless text

      take_filters(words.drop(used), filters + [text])
    end

    def filter_at(words)
      head, name = words
      word = head.delete_prefix('-')
      return [head, 1] if word.include?('*') || FILTERS[word] == false

      takes = FILTERS[word]

      takes && name && [[head, name].join(' '), 2]
    end

    def command_at(words)
      COMMANDS.fetch(words.first, []).each do |shape|
        count = fit(shape, words.drop(1))
        return [words.first, count] if count
      end
      nil
    end

    def whole_command?(words)
      found = command_at(words)
      found && found.last == words.size - 1
    end

    def fit(shape, words)
      shape.reduce(0) do |used, slot|
        count = slot_count(slot, words.drop(used))
        return unless count

        used + count
      end
    end

    def slot_count(slot, words)
      if slot == :numbers
        return words.take_while { |word| word.match?(NUMBER) }.size
      end

      words.first && word_fits?(slot, words.first) ? 1 : nil
    end

    def word_fits?(slot, word)
      slot == :name || slot == word || (slot == :color && COLORS.include?(word))
    end
  end
end
