require_relative '../sentence'
require_relative '../commands'

module Dude
  module Helpers
    class BareCommand
      SENT = %w[
        abide abided ask tell reply sub unpub tcr transcript
        background_tasks hooks recap
      ].freeze

      def initialize(sentence)
        @sentence = sentence
      end

      def refused?
        @sentence.command == Commands::MESSAGE &&
          @sentence.filters.any? && @sentence.words.size == 1 &&
          command_word?(word)
      end

      def word = @sentence.words.first

      private

      def command_word?(word)
        return false if SENT.include?(word)
        return false if Dude::Sentence::FILTERS.key?(word)

        Commands::COMMANDS.key?(word) ||
          Dude::Helpers::Cli.all_commands.key?(word) ||
          Dude::Helpers::Cli.map.key?(word)
      end
    end
  end
end
