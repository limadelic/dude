require_relative '../../sentence'
require_relative '../../default_name'
require_relative '../../sentence_help'
require_relative '../../dom/unknown'
require_relative '../../commands'
require_relative 'bare_command'
require_relative '../usage'

module Dude
  module Helpers
    module Entry
      class SentenceCommand
        include Usage

        def initialize(words, registry)
          @words = words
          @registry = registry
          @sentence = Dude::Sentence.new(words)
        end

        def call
          return abort(refusal) if bare.refused?
          return usage if refused?

          run
        rescue Dude::Dom::Unknown => e
          abort e.message
        end

        def words = Dude::DefaultName.words(@sentence, @words)

        def refusal
          return Dude::SentenceHelp.line(bare.word) if bare.unknown_word?

          "#{bare.word} takes no name"
        end

        def refused?
          list_only_elsewhere? || ls_switch? || unknown? || bare.gone?
        end

        private

        def bare = @bare ||= BareCommand.new(@sentence)

        def unknown? = !Commands::COMMANDS.key?(@sentence.command)

        def run = Commands::COMMANDS[@sentence.command].new(
          words,
          @registry
        ).call

        def ls_switch?
          %w[on off].include?(@sentence.command) &&
            @sentence.terms.any? { |term| term.kind == 'ls' }
        end

        def list_only_elsewhere?
          @sentence.list_only? && @sentence.command != Commands::LIST
        end
      end
    end
  end
end
