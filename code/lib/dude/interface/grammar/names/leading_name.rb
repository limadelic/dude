require_relative '../../filters'
require_relative '../sentence/message'
require_relative '../sentence'
require_relative '../../../refusal'

module Dude
  module Interface
    module Grammar
      module Names
        class LeadingName
          NAMED = Filters::NAMED
          FILTERS = Sentence::FILTERS
          Message = Sentence::Message

          VERBS = %w[on off rm -rm mv color timeout]
          FORK = '⑂'
          KEYWORDS = FILTERS.select { |_, takes| takes }.keys
          WORDS = FILTERS.keys - %w[forks]

          def initialize(args, commands, pool)
            @args = args
            @commands = commands
            @pool = pool
          end

          def call
            return leading unless Message.quoted?(@args, method(:known?))

            front = self.class.new([*@args[0...-1], '…'], @commands, @pool)
              .leading[0...-1]
            front = ['@', *front] if front.one? && name?(front.first)
            front + [@args.last]
          end

          def leading
            words = @args.flat_map(&:split)
            return @args unless leads?(words.first, words[1])

            tokens, used = walk(words)
            tokens == words.take(used) ? @args : tokens + tail(used)
          end

          private

          def leads?(word, nxt)
            !word.nil? && (WORDS.include?(word) || plain?(word, nxt))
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
            return [[words.first], 1, :filter] if WORDS.include?(words.first)

            name_piece(words, ctx)
          end

          def name_piece(words, ctx)
            span, used = span_at(words)
            return unless span

            rewrite?(words, used, ctx) ? named(span, used) : [span, used, nil]
          end

          def named(span, used) = [[NAMED, *span], used, :name]

          def keyword(words)
            used = [2, words.size].min
            [words.take(used), used, :keyword]
          end

          def rewrite?(words, used, ctx)
            ctx || !VERBS.include?(words[used]) || message_tail?(words, used)
          end

          def message_tail?(words, used)
            %w[on off].include?(words[used]) && words.size > used + 1
          end

          def span_at(words)
            word = words.first
            return unless plain?(word, words[1])

            fork_at(word, words.drop(1)) ||
              ([[word], 1] if single?(words)) ||
              suffix_at(word)
          end

          def suffix_at(word)
            all = pool.select { |name| name.end_with?("#{FORK} #{word}") }
            return if all.empty?
            return [all.first.split, 1] if all.one?

            raise Refusal, "more than one dude named #{word}: #{all.join ', '}"
          end

          def single?(words)
            known?(words[0]) &&
              !(words[1] == FORK && VERBS.include?(words[3]))
          end

          def fork_at(word, rest)
            mark, second = rest
            own = mark == FORK ? second : mark
            return unless own && plain?(own) && known?("#{word} #{FORK} #{own}")

            [[word, FORK, own], mark == FORK ? 3 : 2]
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

          def name?(word) = known?(word) && !VERBS.include?(word)

          def plain?(word, nxt = nil)
            return false if VERBS.include?(word) || word.include?('*')
            return true if nxt == 'migos' && known?(word)

            !Sentence.known?(word) && !@commands.include?(word.tr('-', '_'))
          end

          def pool = @names ||= @pool.call
        end
      end
    end
  end
end
