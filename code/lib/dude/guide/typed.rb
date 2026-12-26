require 'shellwords'
require_relative 'reject'
require_relative 'read_shapes'

module Dude
  module Guide
    module Typed
      REFUSED = "Nah, man. In here it's the book's commands only.\n"
      BOOK = "That one doesn't run in here yet, man. Use your own terminal.\n"
      SHELL = /[;|&><`\n]|\$\(/

      def self.words(line)
        raise Reject.new(422, REFUSED) if SHELL.match?(line.to_s)

        words = split(line)
        return words if ReadShapes.new.allow?(words)

        raise Reject.new(422, refusal(words))
      end

      def self.refusal(words)
        word = words.first.to_s.delete_prefix('-')
        known = [*Dude::Commands::COMMANDS.words, *ReadShapes.cli_words]
        known.include?(word) ? BOOK : REFUSED
      end

      def self.split(line)
        first, *words = Shellwords.split(line.to_s)
        first == 'dude' ? words : raise(ArgumentError)
      rescue ArgumentError
        raise Reject.new(422, REFUSED)
      end
    end
  end
end
