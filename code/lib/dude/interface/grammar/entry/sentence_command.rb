require_relative '../../../terminal'
require_relative '../../filters'
require_relative '../sentence'
require_relative '../names/default_name'
require_relative '../sentence_help'
require_relative '../../../dudes/dom/unknown'
require_relative '../../../dudes/dom/cards'
require_relative '../../commands'
require_relative 'bare_command'
require_relative '../../commands/notes/local_named'
require_relative '../../commands/notes/local_set'
require_relative '../../target/selection'
require_relative '../../commands/power/doms_switch'
require_relative '../../commands/power/switch_command'
require_relative '../../bar'
require_relative '../../commands/usage'

module Dude
  module Interface
    module Grammar
      module Entry
        class SentenceCommand
          Grammar = Interface::Grammar
          Bar = Interface::Bar
          Selection = Interface::Target::Selection
          include Interface::Commands::Usage
          include Grammar
          include Grammar::Names
          include Dudes::Dom
          include Dude::Interface::Commands::Notes
          include Commands
          NAMED = Filters::NAMED
          SWITCHES = Bar::SWITCHES
          SORT = Bar::SORT
          Power = Interface::Commands::Power
          DomsSwitch = Power::DomsSwitch
          SwitchCommand = Power::SwitchCommand

          def initialize(words, registry)
            @words = words
            @registry = registry
            @sentence = Sentence.new(words)
          end

          def call = bare.global_word? ? bare.run_global : route

          def route
            return named_bar if named_bar?
            return Terminal.abort(refusal) if bare.refused? && !named_local?

            refused? ? usage : dispatch
          rescue Unknown => e
            Terminal.abort e.message
          end

          def words = DefaultName.words(@sentence, @words)

          def refusal
            return SentenceHelp.line(bare.word) if bare.unknown_word?
            return 'bar takes one name' if set_bar?

            "#{phrase} takes no name"
          end

          def named_local?
            @sentence.command == MESSAGE &&
              @sentence.words == ['local'] &&
              @sentence.terms.any? { _1.kind == NAMED }
          end

          def set?
            @sentence.command == MESSAGE &&
              @sentence.words.first == 'set' && @sentence.words.size > 2 &&
              @sentence.terms.all? { _1.kind == NAMED }
          end

          def named_bar?
            @sentence.command == MESSAGE &&
              @sentence.words.first == 'bar' && single_name? && !bar_switch? &&
              bar_tail?
          end

          def bar_tail?
            tail = @sentence.words.drop(1)
            tail.empty? || Bar.piece?(tail.first)
          end

          def named_bar
            name, = Selection.new(@words, @registry).dude_names
            Bar.new.named(name, *@sentence.words.drop(1))
          end

          def bar_switch?
            tail = @sentence.words.drop(1)
            (tail & [*SWITCHES, SORT]).any?
          end

          def refused?
            misplaced? || ls_switch? || unknown? || bare.gone?
          end

          private

          def bare = @bare ||= BareCommand.new(@sentence)

          def set_bar? = bare.word == 'bar' && !single_name?

          def single_name? =
            @sentence.terms.map(&:kind) == [NAMED]

          def phrase
            bare.word == 'bar' ? @sentence.words.join(' ') : bare.word
          end

          def unknown? = !COMMANDS.key?(@sentence.command)

          def dispatch = doms_switch? ? doms_run : run

          def run
            return LocalNamed.new(@words, @registry).call if named_local?
            return Cards.new(dom_name, @registry).call if dom_cards?
            return LocalSet.new(@words, @registry).call if set?

            COMMANDS[@sentence.command].new(words, @registry).call
          end

          def doms_run
            dudes = DomsSwitch.new(@sentence, @registry).dudes
            switch = SwitchCommand.new(@words, @registry, dudes:)
            @sentence.command == 'on' ? switch.on : switch.off
          end

          def doms_switch? = DomsSwitch.for?(@sentence)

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
            @sentence.list_only? && @sentence.command != LIST && !doms_switch?
          end
        end
      end
    end
  end
end
