require_relative '../../terminal'
require_relative '../../filters'
require_relative '../../interface/grammar/name'
require_relative '../../interface/grammar/sentence'
require_relative '../../dudes/no_dude'
require_relative '../../interface/grammar/section_name'
require_relative '../../interface/grammar/switch_name'
require_relative '../../interface/grammar/fork_last'
require_relative 'sentence_command'
require_relative '../usage'
require_relative '../book_shell'
require_relative '../registry'
require_relative '../../local/body'

module Dude
  module Helpers
    module Entry
      module SentenceEntry
        Grammar = Interface::Grammar
        include Interface
        NoDude = Dudes::NoDude
        include Usage
        include Grammar
        include Filters
        Body = Local::Body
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
          return usage if dashed?(args)

          args = checked(args, LOADED)
          return super unless Sentence.starts?(args)

          SentenceCommand.new(args, LOADED).call
        end

        def checked(args, registry)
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
          first, second, *rest = args - ['cat']
          return first if verb?(second) && nobody?(first, registry)
          return second if takes_name?(first, rest) && nobody?(second, registry)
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
          registry.roster.keys.any? do |name|
            name == word || name.end_with?(".#{word}", "⑂ #{word}")
          end
        end

        def free?(word)
          !typed.include?(word) && !Sentence.known?(word)
        end

        def rewrite(args, registry)
          args = ForkLast.call(args)
          swap(args) || bar_name(args, registry) ||
            SectionName.new(args, registry).call ||
            SwitchName.rewrite(
              args, registry, commands.keys, typed, switches
            )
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
          word && SINGLE.match?(word) && free?(word) &&
            !word.match?(NUMBER)
        end

        def typed = all_commands.keys + map.keys

        def switches
          all_commands.select { |_, cmd| cmd.usage.match?(/\b(on|off)\b/) }.keys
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
