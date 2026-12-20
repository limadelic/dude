require_relative '../sentence'
require_relative '../dom/unknown'
require_relative '../commands'
require_relative 'doms_command'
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
        return DomsCommand.new(@words, @registry).call if doms?
        return usage unless Commands::COMMANDS.key?(@sentence.command)

        Commands::COMMANDS[@sentence.command].new(@words, @registry).call
      rescue Dude::Dom::Unknown => e
        abort e.message
      end

      private

      def doms?
        @sentence.terms.any? { |term| term.kind == 'doms' }
      end
    end
  end
end
