module Dude
  class CommandShapes
    COLORS = %w[red blue green yellow purple orange pink cyan default]
    NUMBER = /\A\d+\z/
    JOIN = '⑂'
    COMMANDS = {
      'on' => [[]], 'off' => [[]], 'sort' => [[]], 'eli' => [[]], '-rm' => [[]],
      'rm' => [[:numbers]], 'color' => [[:color]],
      'mv' => [['dom', :name, 'fork', :name], ['dom', :name], [:name]],
      'new' => [
        ['solo', :name, 'color', :color], ['solo', :name], ['fork', :name],
        ['dom', :name, :name], ['dom', :name]
      ]
    }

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

    def name_size(words) = words[1] == JOIN ? 3 : 1

    private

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
      return name_size(words) if slot == :name && words.first

      word_fits?(slot, words.first) ? 1 : nil
    end

    def word_fits?(slot, word)
      slot == word || (slot == :color && COLORS.include?(word))
    end
  end
end
