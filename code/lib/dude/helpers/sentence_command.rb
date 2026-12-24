require_relative '../sentence'
require_relative '../default_name'
require_relative '../dom/unknown'
require_relative '../commands'
require_relative 'usage'

module Dude
  module Helpers
    class SentenceCommand
      include Usage

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
      end

      def call
        return usage if list_only_elsewhere? || unknown?

        run
      rescue Dude::Dom::Unknown => e
        abort e.message
      end

      private

      def unknown? = !Commands::COMMANDS.key?(@sentence.command)

      def run
        words = Dude::DefaultName.words(@sentence, @words)
        Commands::COMMANDS[@sentence.command].new(words, @registry).call
      end

      def list_only_elsewhere?
        @sentence.list_only? && @sentence.command != Commands::LIST
      end
    end
  end
end
