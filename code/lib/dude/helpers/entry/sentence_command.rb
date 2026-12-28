require_relative '../../filters'
require_relative '../../grammar/sentence'
require_relative '../../grammar/default_name'
require_relative '../../grammar/sentence_help'
require_relative '../../dom/unknown'
require_relative '../../commands'
require_relative 'bare_command'
require_relative '../notes/local_named'
require_relative '../usage'

module Dude
  module Helpers
    module Entry
      class SentenceCommand
        include Usage

        def initialize(words, registry)
          @words = words
          @registry = registry
          @sentence = Dude::Grammar::Sentence.new(words)
        end

        def call
          return abort(refusal) if bare.refused? && !named_local?
          return usage if refused?

          run
        rescue Dude::Dom::Unknown => e
          abort e.message
        end

        def words = Dude::Grammar::DefaultName.words(@sentence, @words)

        def refusal
          return Grammar::SentenceHelp.line(bare.word) if bare.unknown_word?

          "failed: #{bare.word} takes no name"
        end

        def named_local?
          @sentence.command == Commands::MESSAGE &&
            @sentence.words == ['local'] &&
            @sentence.terms.any? { _1.kind == Filters::NAMED }
        end

        def refused?
          misplaced? || ls_switch? || unknown? || bare.gone?
        end

        private

        def bare = @bare ||= BareCommand.new(@sentence)

        def unknown? = !Commands::COMMANDS.key?(@sentence.command)

        def run
          return Notes::LocalNamed.new(@words, @registry).call if named_local?

          Commands::COMMANDS[@sentence.command].new(words, @registry).call
        end

        def ls_switch?
          %w[on off].include?(@sentence.command) &&
            @sentence.terms.any? { |term| term.kind == 'ls' }
        end

        def misplaced?
          @sentence.list_only? && @sentence.command != Commands::LIST
        end
      end
    end
  end
end
