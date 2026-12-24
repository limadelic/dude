require_relative 'command_shapes'
require_relative 'sentence'
require_relative 'silo/known'
require_relative 'silo/paint'

module Dude
  class SwitchName
    WORDS = %w[on off rm -rm mv color]
    REMOVED = '-rm'

    def self.rewrite(args, registry, commands)
      new(args, registry, commands).call
    end

    def initialize(args, registry, commands)
      @args = args
      @registry = registry
      @commands = commands
      @words = args.flat_map(&:split)
    end

    def call
      group, word, rest = switch_group
      return @args if command? || !group || dude_set?(group)

      name = named(group, word == REMOVED ? @registry.removed : pool)
      name ? ['silo', *name.split(' '), word, *rest] : @args
    end

    private

    def pool
      @pool ||= Dude::Silo::Known.new(@registry).names - @registry.removed
    end

    def command?
      word = @words.first
      @commands.include?(word) && !@registry.roster.key?(word) &&
        !WORDS.include?(word)
    end

    def switch_group
      at = @words.index { |word| WORDS.include?(word) }
      at && group_at(at)
    end

    def group_at(at)
      word = @words[at]
      before, after = @words.take(at), @words.drop(at + 1)
      return mv_or_color(word, before, after) if %w[mv color].include?(word)

      return unless [before, after].count(&:any?) == 1

      [[before, after].find(&:any?), word, []]
    end

    def mv_or_color(word, before, after)
      word == 'mv' ? mv_at(before, after) : color_group(before, after)
    end

    def mv_group(before, after)
      [before, 'mv', after] if before.any? && move?(after)
    end

    def color_group(before, after)
      return front_color(after) if before.empty?
      return unless after.size <= 1 && after.all? { |word| colour?(word) }

      [before, 'color', after]
    end

    def front_color(after)
      return if after.empty? || after.size > 2
      return if after.one? && colour?(after.first)
      return if after.size == 2 && !colour?(after.last)

      [[after.first], 'color', after.drop(1)]
    end

    def colour?(word) = word.match?(Dude::Silo::Paint::COLOR)

    def mv_at(before, after)
      before.empty? ? front_mv(after) : mv_group(before, after)
    end

    def front_mv(after)
      name, *rest = after
      [[name], 'mv', rest] if name && name != 'dom' && move?(rest)
    end

    def move?(after)
      one = after.size == 1 && after.first != 'dom'
      one || dom_name?(after) || fork_name?(after)
    end

    def dom_name?(after)
      after.size == 2 && after.first == 'dom'
    end

    def fork_name?(after)
      after.size == 3 && after[1] == '⑂'
    end

    def dude_set?(group)
      sentence = Sentence.new(group)
      sentence.command == Commands::LIST &&
        sentence.terms.any? { |term| dude?(term) }
    end

    def dude?(term)
      return false unless term.name

      @registry.roster.any? do |name, row|
        [name, row['dom'], name.split('.').first].include?(term.name)
      end
    end

    def named(group, names)
      full = group.join(' ')
      joined = group.join(' ⑂ ')
      return full if names.include?(full)
      return joined if group.size == 2 && names.include?(joined)

      role(group.first, names) if group.one? && plain_word?(group.first)
    end

    def plain_word?(word)
      !Sentence.known?(word) && !word.include?('*') &&
        !word.match?(Sentence::MINUS) && !word.match?(CommandShapes::NUMBER)
    end

    def role(word, names)
      found = names.select { |name| name.end_with?(".#{word}") }
      return found.first if found.one?

      message = "more than one dude named #{word}: #{found.join(', ')}"
      abort(found.empty? ? "no dude named #{word}" : message)
    end
  end
end
