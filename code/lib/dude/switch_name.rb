require_relative 'command_shapes'
require_relative 'sentence'

module Dude
  class SwitchName
    WORDS = %w[on off rm -rm mv]
    REMOVED = '-rm'

    def self.rewrite(args, roster, commands, removed = {})
      new(args, roster, commands, removed).call
    end

    def initialize(args, roster, commands, removed)
      @args = args
      @roster = roster
      @commands = commands
      @removed = removed
      @words = args.flat_map(&:split)
    end

    def call
      group, word, rest = switch_group
      return @args if command? || !group || dude_set?(group)

      name = named(group, word == REMOVED ? @removed : @roster)
      name ? ['silo', *name.split(' '), word, *rest] : @args
    end

    private

    def command?
      word = @words.first
      @commands.include?(word) && !@roster.key?(word) && !WORDS.include?(word)
    end

    def switch_group
      at = @words.index { |word| WORDS.include?(word) }
      at && group_at(at)
    end

    def group_at(at)
      word = @words[at]
      before, after = @words.take(at), @words.drop(at + 1)
      return mv_group(before, after) if word == 'mv'
      return unless [before, after].count(&:any?) == 1

      [[before, after].find(&:any?), word, []]
    end

    def mv_group(before, after)
      [before, 'mv', after] if before.any? && move?(after)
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

      @roster.any? do |name, row|
        [name, row['dom'], name.split('.').first].include?(term.name)
      end
    end

    def named(group, pool)
      full = group.join(' ')
      joined = group.join(' ⑂ ')
      return full if pool.key?(full)
      return joined if group.size == 2 && pool.key?(joined)

      role(group.first, pool) if group.one? && plain_word?(group.first)
    end

    def plain_word?(word)
      !Sentence.known?(word) && !word.include?('*') &&
        !word.match?(Sentence::MINUS) && !word.match?(CommandShapes::NUMBER)
    end

    def role(word, pool)
      names = pool.keys.select { |name| name.end_with?(".#{word}") }
      return names.first if names.one?

      message = "more than one dude named #{word}: #{names.join(', ')}"
      abort(names.empty? ? "no dude named #{word}" : message)
    end
  end
end
