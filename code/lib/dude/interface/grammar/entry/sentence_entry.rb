require_relative '../../../terminal'
require_relative '../../filters'
require_relative '../../../dudes/no_dude'
require_relative '../../../dudes/dom/jobs/point'
require_relative '../../../dudes/lists/known'
require_relative '../../bar'
require_relative '../name'
require_relative '../sentence'
require_relative '../names/section_name'
require_relative '../names/edit_name'
require_relative '../names/switch_name'
require_relative '../names/fork_last'
require_relative '../names/forgotten_move'
require_relative 'sentence_command'
require_relative 'help_lists'
require_relative 'whole_name'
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
          Point = Dudes::Dom::Jobs::Point
          Known = Dudes::Lists::Known
          include Interface::Commands::Usage
          include Grammar::Names
          include Filters
          include HelpLists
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

          NAME_VERBS = [*Body.words, 'on', 'off', 'rm', 'ls'].freeze
          WORDS = [*SHOWN, *ALIASES.keys, *SWITCHES, SORT]
          DASHED = /\A(--|-[hD?]\z)/

          def start(args = Terminal.args, config = {})
            return usage if args.first != 'yolo' && args.first(2).any?(DASHED)
            return move_dom(args) if Point.form(args)

            args = checked(WholeName.check(args, LOADED), LOADED)
            return super unless Sentence.starts?(args) || section?(args)

            SentenceCommand.new(args, LOADED).call
          end

          def section?(args) = BareCommand.section?(args)

          def move_dom(args) = Point.new(*Point.form(args), LOADED).call

          def checked(args, registry)
            ForgottenMove.new(args, registry).check!
            rewrite(args, registry).tap { check_named(_1, registry, args) }
          end

          def check_named(args, registry, given)
            return usage if args == %w[usage] && given != args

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
            named?(word) && !registry.doms.key?(word) &&
              !Known.new(registry).answers?(word)
          end

          def free?(word) = !typed.include?(word) && !Sentence.known?(word)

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

          def handle_no_command_error(word = nil, *)
            return usage if word.nil? || !nobody?(word, LOADED)

            raise NoDude.stray(word, LOADED)
          end

          def command_help(shell, word)
            return usage unless all_commands.key?(normalize_command_name(word))

            super
          end
        end
      end
    end
  end
end
