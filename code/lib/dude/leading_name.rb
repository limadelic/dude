require_relative 'sentence'

module Dude
  class LeadingName
    VERBS = %w[on off rm -rm mv color]
    FORK = '⑂'
    KEYWORDS = Sentence::FILTERS.select { |_, takes| takes }.keys

    def initialize(args, commands, pool)
      @args = args
      @commands = commands
      @pool = pool
    end

    def call
      words = @args.flat_map(&:split)
      return @args unless leads?(words.first)

      tokens, used = walk(words)
      return @args if tokens == words.take(used)

      tokens + tail(used)
    end

    private

    def leads?(word)
      !word.nil? && (KEYWORDS.include?(word) || plain?(word))
    end

    def walk(words, ctx = nil)
      part = piece(words, ctx)
      return [[], 0] unless part

      tokens, used, now = part
      more, rest = walk(words.drop(used), now)
      [tokens + more, used + rest]
    end

    def piece(words, ctx)
      return if words.empty?
      return keyword(words) if KEYWORDS.include?(words.first)

      span, used = span_at(words)
      return unless span

      rewrite?(words, used, ctx) ? named(span, used) : [span, used, nil]
    end

    def named(span, used)
      [['silo', *span], used, :name]
    end

    def keyword(words)
      used = [2, words.size].min
      [words.take(used), used, :keyword]
    end

    def rewrite?(words, used, ctx)
      ctx || !VERBS.include?(words[used])
    end

    def span_at(words)
      word = words.first
      return unless plain?(word)

      fork_at(word, words.drop(1)) || ([[word], 1] if single?(words))
    end

    def single?(words)
      known?(words.first) && !(words[1] == FORK && VERBS.include?(words[3]))
    end

    def fork_at(word, rest)
      mark, second = rest
      name = mark == FORK ? second : mark
      return unless name && plain?(name) && known?("#{word} #{FORK} #{name}")

      [[word, FORK, name], mark == FORK ? 3 : 2]
    end

    def tail(used)
      at = owner(used)
      return [] unless at

      i, k = at
      [@args[i].split(' ', k + 1)[k], *@args.drop(i + 1)]
    end

    def owner(used)
      @args.each_with_index.flat_map do |arg, i|
        arg.split.each_index.map { |k| [i, k] }
      end[used]
    end

    def known?(name) = pool.include?(name)

    def plain?(word)
      !Sentence.known?(word) && !@commands.include?(word.tr('-', '_')) &&
        !VERBS.include?(word)
    end

    def pool = @names ||= @pool.call
  end
end
