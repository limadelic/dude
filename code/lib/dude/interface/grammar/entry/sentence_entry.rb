require_relative '../../../terminal'
require_relative '../../filters'
require_relative '../../../dudes/no_dude'
require_relative '../../../dudes/parentage'
require_relative '../../bar'
require_relative '../name'
require_relative '../sentence'
require_relative '../names/section_name'
require_relative '../names/edit_name'
require_relative '../names/switch_name'
require_relative '../names/fork_last'
require_relative '../names/forgotten_move'
require_relative 'sentence_command'
require_relative '../../commands/usage'
require_relative '../../help/book_shell'
require_relative '../../registry'
require_relative '../../../local/body'

module Dude
  module Interface
    module Grammar
      module Entry
        module SentenceEntry
          NoDude = Dudes::NoDude
          Parentage = Dudes::Parentage
          include Interface::Commands::Usage
          include Grammar::Names
          include Filters
          Body = Local::Body
          Registry = Interface::Registry
          LOADED = Registry::LOADED
          SHOWN = Bar::SHOWN
          ALIASES = Bar::State::ALIASES
          SWITCHES = Bar::SWITCHES
          SORT = Bar::SORT
          FILTERS = Sentence::FILTERS
          SINGLE = Name::SINGLE
          NUMBER = CommandShapes::NUMBER

          BookShell = Help::BookShell
          NAME_VERBS = [*Body.words, 'on', 'off', 'rm', 'ls'].freeze
          WORDS = [*SHOWN, *ALIASES.keys, *SWITCHES, SORT]
          DASHED = /\A(--|-[hD?]\z)/

          def start(args = Terminal.args, config = {})
            return usage if dashed?(args)

            args = checked(args, LOADED)
            return super unless Sentence.starts?(args) || section?(args)

            SentenceCommand.new(args, LOADED).call
          end

          def section?(args) = BareCommand.section?(args)

          def checked(args, registry)
            ForgottenMove.new(args, registry).check!
            rewrite(args, registry).tap { check_named(_1, registry) }
          end

          def dashed?(args)
            args.first != 'yolo' && args.first(2).any?(DASHED)
          end

          def check_named(args, registry)
            name = unnamed(args, registry)
            raise NoDude.named(name, registry) if name
          end

          def unnamed(args, registry)
            first, other, *rest = args - ['cat']
            return first if verb?(other) && nobody?(first, registry)
            return other if takes_name?(first, rest) && nobody?(other, registry)
          end

          def takes_name?(word, rest)
            return rest.size == 1 if word == 'mv'

            rest.empty? && NAME_VERBS.include?(word)
          end

          def verb?(word)
            return true if word == 'ls'
            return false if word.nil?
            return false if FILTERS.key?(word)

            typed.include?(word) || Sentence.known?(word)
          end

          def nobody?(word, registry)
            named?(word) && !registry.doms.key?(word) && !owned?(word, registry)
          end

          def owned?(word, registry)
            Parentage.new(registry.roster).answering(word).any?
          end

          def free?(word)
            !typed.include?(word) && !Sentence.known?(word)
          end

          def rewrite(args, registry)
            args = ForkLast.call(args)
            swap(args) || bar_name(args, registry) ||
              EditName.new(args, registry).call ||
              SectionName.new(args, registry).call ||
              SwitchName.rewrite(args, registry, commands.keys, typed, switches)
          end

          def bar_name(args, registry)
            word, *rest = args
            name = rest.join(' ')
            return unless word == 'bar' && registry.roster.key?(name)
            return if WORDS.include?(name)

            [NAMED, name, word]
          end

          def swap(args)
            set, name, *rest = args.flat_map(&:split)
            return unless rest.empty? && numbered?(set) && named?(name)

            [NAMED, name, set]
          end

          def numbered?(set)
            SETS.key?(set) && Filters.sources[set].respond_to?(:clear)
          end

          def named?(word)
            word && SINGLE.match?(word) && free?(word) && !word.match?(NUMBER)
          end

          def typed = all_commands.keys + map.keys

          def switches
            all_commands.select { |_, cmd| cmd.usage.match?(/\b(on|off)\b/) }
              .keys
          end

          def handle_no_command_error(*)
            usage
          end

          def help(shell, subcommand = false)
            super(BookShell.new(shell), subcommand)
            shell.say "Sentence: dude FILTERS [COMMAND]"
            shell.say "Sentence filters: #{Sentence.filter_words}"
            shell.say "Sentence commands: #{Sentence.verbs}"
          end
        end
      end
    end
  end
end
