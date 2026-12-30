require_relative '../../filters'
require_relative '../../commands'
require_relative '../command_shapes'
require_relative '../sentence'
require_relative 'at_name'
require_relative 'leading_name'
require_relative 'group_name'
require_relative '../../../dudes/moves/aside'
require_relative '../../../dudes/lists/known'
require_relative '../../../dudes/roster/off'
require_relative '../../../dudes/parentage'
require_relative '../on_off_dude'
require_relative '../value_group'

module Dude
  module Interface
    module Grammar
      module Names
        class SwitchName
          include Dudes
          Aside = Dudes::Moves::Aside
          NAMED = Filters::NAMED
          LIST = Commands::LIST
          Known = Lists::Known
          Off = Dudes::Roster::Off
          PATTERNS = ValueGroup::PATTERNS
          WORDS = LeadingName::VERBS
          GROUPS = ['mv', *PATTERNS.keys]
          REMOVED = '-rm'
          def self.rewrite(args, registry, commands, typed, switches)
            pool = -> { Known.pool(registry) + registry.removed }
            leads = LeadingName.new(args, typed, pool).call
            new(leads, registry, commands, switches).call
          end

          def initialize(args, registry, commands, switches)
            @args = args
            @registry = registry
            @commands = commands
            @switches = switches
            @at = AtName.new(args, commands)
          end

          def call = @at.special || switched

          private

          def switched
            group, word, rest = switch_group
            return @at.head unless group
            return usage if group.any? { |part| @at.name_of(part).nil? }

            named(group, word, @at.mv_rest(word, rest))
          end

          def named(group, word, rest)
            return usage if rest.include?(nil)

            on_off = OnOffDude.new(@registry, @switches, @at)
            return @args if command? || on_off.taken?(group, word, rest)
            return @args if dude_set?(@at.strip(group))

            named_args(group, word, rest)
          end

          def words = @args.flat_map(&:split)

          def usage = %w[usage]

          def named_args(group, word, rest)
            name = GroupName.new(
              word == REMOVED ? removed_pool : pool
            ).named(@at.strip(group), marked: @at.marked?(group))
            return [NAMED, *parts(name, word), word, *rest] if name
            return [*rest, word, *group] if front_dom?(word, rest)

            group.size > 1 && @at.marked?(group) ? usage : @args
          end

          def parts(name, word) = word == REMOVED ? [name] : name.split(' ')

          def front_dom?(word, rest) =
            word == 'mv' && words.first == 'mv' && dom_name?(rest)

          def pool = @pool ||= Known.new(@registry).pool + @registry.removed

          def removed_pool = Aside.names(@registry) + Off.new.names

          def command?
            word = words.first
            @commands.include?(word) && !@registry.roster.key?(word) &&
              !WORDS.include?(word)
          end

          def switch_group
            at = words.index { |word| WORDS.include?(word) }
            at && !words.take(at).include?('set') && group_at(at)
          end

          def group_at(at)
            word = words[at]
            before, after = words.take(at), words.drop(at + 1)
            return group_of(word, before, after) if GROUPS.include?(word)

            return unless [before, after].count(&:any?) == 1

            [[before, after].find(&:any?), word, []]
          end

          def group_of(word, before, after)
            return mv_at(before, after) if word == 'mv'

            ValueGroup.new(word, PATTERNS[word]).call(before, after)
          end

          def mv_group(before, after)
            [before, 'mv', after] if move?(after) || mid?(after, 'dom')
          end

          def mv_at(before, after)
            before.empty? ? front_mv(after) : mv_group(before, after)
          end

          def front_mv(after)
            name, *rest = after
            [[name], 'mv', rest] if name && name != 'dom' && move?(rest)
          end

          def move?(after) =
            (after.size == 1 && after.first != 'dom') || dom_name?(after) ||
              mid?(after, '⑂')

          def dom_name?(after) = after.size == 2 && after.first == 'dom'

          def mid?(after, mark) = after.size == 3 && after[1] == mark

          def dude_set?(group)
            sentence = Sentence.new(group)
            sentence.command == LIST &&
              sentence.terms.any? { |term| dude?(term) }
          end

          def dude?(term)
            return false unless term.name

            parentage = Parentage.new(@registry.roster)
            @registry.roster.any? do |name, _row|
              [name, parentage.dom(name), name.split('.').first]
                .include?(term.name)
            end
          end
        end
      end
    end
  end
end
