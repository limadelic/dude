require_relative '../../terminal'
require_relative '../../filters'
require_relative '../../grammar/sentence'
require_relative '../../grammar/default_name'
require_relative '../../grammar/sentence_help'
require_relative '../../dom/unknown'
require_relative '../../commands'
require_relative 'bare_command'
require_relative '../notes/local_named'
require_relative '../notes/dom_cards'
require_relative '../notes/local_edit'
require_relative '../selection'
require_relative '../../bar'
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
          return named_bar if named_bar?
          return Terminal.abort(refusal) if bare.refused? && !named_local?

          refused? ? usage : run
        rescue Dude::Dom::Unknown => e
          Terminal.abort e.message
        end

        def words = Dude::Grammar::DefaultName.words(@sentence, @words)

        def refusal
          return Grammar::SentenceHelp.line(bare.word) if bare.unknown_word?
          return 'bar takes one name' if set_bar?

          "#{phrase} takes no name"
        end

        def named_local?
          @sentence.command == Commands::MESSAGE &&
            @sentence.words == ['local'] &&
            @sentence.terms.any? { _1.kind == Filters::NAMED }
        end

        def edit?
          @sentence.command == Commands::MESSAGE &&
            @sentence.words.first == 'edit' && @sentence.words.size > 2 &&
            (@sentence.terms.empty? || single_name?)
        end

        def named_bar?
          @sentence.command == Commands::MESSAGE &&
            @sentence.words.first == 'bar' && single_name? && !bar_switch? &&
            bar_tail?
        end

        def bar_tail?
          tail = @sentence.words.drop(1)
          tail.empty? || Dude::Bar.piece?(tail.first)
        end

        def named_bar
          name, = Selection.new(@words, @registry).dude_names
          Dude::Bar.new.named(name, *@sentence.words.drop(1))
        end

        def bar_switch?
          tail = @sentence.words.drop(1)
          (tail & [*Dude::Bar::SWITCHES, Dude::Bar::SORT]).any?
        end

        def refused?
          misplaced? || ls_switch? || unknown? || bare.gone?
        end

        private

        def bare = @bare ||= BareCommand.new(@sentence)

        def set_bar? = bare.word == 'bar' && !single_name?

        def single_name? =
          @sentence.terms.map(&:kind) == [Filters::NAMED]

        def phrase = bare.word == 'bar' ? @sentence.words.join(' ') : bare.word

        def unknown? = !Commands::COMMANDS.key?(@sentence.command)

        def run
          return Notes::LocalNamed.new(@words, @registry).call if named_local?
          return Notes::DomCards.new(dom_name, @registry).call if dom_cards?
          return Notes::LocalEdit.new(@words, @registry).call if edit?

          Commands::COMMANDS[@sentence.command].new(words, @registry).call
        end

        def dom_cards?
          @sentence.command == 'cards' && @sentence.terms.size == 1 &&
            dom_term?(@sentence.terms.first)
        end

        def dom_term?(term) = term.kind == 'dom' && term.name && !term.minus?

        def dom_name = @sentence.terms.first.name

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
