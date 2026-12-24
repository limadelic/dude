require_relative 'sentence'

module Dude
  class OnName
    ON = 'on'

    def self.rewrite(args, roster, commands) = new(args, roster, commands).call

    def initialize(args, roster, commands)
      @args = args
      @roster = roster
      @commands = commands
      @words = args.flat_map(&:split)
    end

    def call
      group = on_group
      return @args if command? || !group || dude_set?(group)

      name = named(group)
      name ? ['silo', *name.split(' '), ON] : @args
    end

    private

    def command?
      word = @words.first
      @commands.include?(word) && !@roster.key?(word)
    end

    def on_group
      at = @words.index(ON)
      return unless at

      before, after = @words.take(at), @words.drop(at + 1)
      [before, after].find(&:any?) if [before, after].one?(&:any?)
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

    def named(group)
      full = group.join(' ')
      joined = group.join(' ⑂ ')
      return full if @roster.key?(full)
      return joined if group.size == 2 && @roster.key?(joined)

      role(group.first) if group.one? && plain_word?(group.first)
    end

    def plain_word?(word)
      !Sentence.known?(word) && !word.include?('*') &&
        !word.match?(Sentence::MINUS)
    end

    def role(word)
      names = @roster.keys.select { |name| name.end_with?(".#{word}") }
      return names.first if names.one?

      message = "more than one dude named #{word}: #{names.join(', ')}"
      abort(names.empty? ? "no dude named #{word}" : message)
    end
  end
end
