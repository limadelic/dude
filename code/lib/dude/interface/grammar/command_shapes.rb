require_relative '../commands'

module Dude
  module Interface
    module Grammar
      class CommandShapes
        COMMANDS = Commands::COMMANDS

        NUMBER = /\A\d+\z/
        ITEM = /\A[1-9]\d*\z/
        JOIN = '⑂'
        SLOTS = {
          numbers: ->(words) do
            words.take_while { |word| word.match?(ITEM) }.size
          end,
          number: ->(words) { 1 if words.first&.match?(ITEM) },
          text: ->(words) { words.size if words.first&.match?(/\S/) }
        }.freeze

        def initialize(commands = COMMANDS)
          @commands = commands
        end

        def command?(word) = shapes(word).any?

        def verbs = @commands.shown.select { |word| command?(word) }

        def command_at(words)
          found = shape_at(words)
          return unless found

          [found.first, found.last + tail_size(words, found.last)]
        end

        def whole?(words)
          found = command_at(words)
          found && found.last == words.size - 1
        end

        def tail_started?(words)
          found = shape_at(words)
          return false unless found

          tail = tail_of(words.first, words[1])
          return false unless tail

          tail.first === words[1 + found.last]
        end

        def tail_last?(name, solo, rest)
          tail = tail_of(name, solo.first)
          return false unless tail && fit(tail, rest) == rest.size

          whole?([name, *solo, *rest])
        end

        def name_size(words) = words[1] == JOIN ? 3 : 1

        private

        def shape_at(words)
          shapes(words.first).each do |shape|
            count = fit(shape, words.drop(1))
            return [words.first, count] if count
          end
          nil
        end

        def shapes(word)
          return [] unless @commands.key?(word)

          @commands[word].shapes
        end

        def tail_size(words, used)
          tail = tail_of(words.first, words[1])
          return 0 unless tail

          fit(tail, words.drop(1 + used)) || 0
        end

        def tail_of(name, head)
          klass = @commands[name]
          return unless klass.respond_to?(:tail)

          klass.tail[head]
        end

        def fit(shape, words)
          shape.reduce(0) do |used, slot|
            count = slot_count(slot, words.drop(used))
            return unless count

            used + count
          end
        end

        def slot_count(slot, words)
          return SLOTS[slot].call(words) if SLOTS.key?(slot)
          return name_size(words) if slot == :name && words.first

          slot === words.first ? 1 : nil
        end
      end
    end
  end
end
