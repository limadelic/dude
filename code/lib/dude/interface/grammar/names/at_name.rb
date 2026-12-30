require_relative '../sentence/message'
require_relative '../name'
require_relative '../../../refusal'
require_relative '../sentence'
require_relative '../../../commands'
require_relative '../../../filters'

module Dude
  module Interface
    module Grammar
      module Names
        class AtName
          include Filters
          COMMANDS = Commands::COMMANDS
          MINUS = Sentence::MINUS
          FILTERS = Sentence::FILTERS
          Message = Sentence::Message
          AT = NAMED

          def initialize(args, commands)
            @args = args
            @commands = commands
            @words = args.flat_map(&:split)
          end

          def special
            return %w[usage] if bare_mv?
            return new_args if @args.first == 'new'
            return mv_args if @args.first == 'mv' && @args.size == 2
          end

          def head
            pair_name? ? named_first(@args.first, [@args.last]) : split_head
          end

          def name_of(word)
            return word unless at_word?(word)

            name = word.delete_prefix(AT)
            name if Name.good?(name)
          end

          def plain?(group)
            group.one? && !marked?(group) && Sentence.known?(group.first)
          end

          def marked?(group) = group.any? { |word| at?(word) }

          def strip(group)
            group.map { |word| at?(word) ? word.delete_prefix(AT) : word }
          end

          def mv_rest(word, rest)
            return rest unless word == 'mv' && rest.size == 1

            [target(rest.first)]
          end

          private

          def pair_name? = Message.pair?(@args) && at_word?(@args.first)

          def split_head
            word, second, *rest = @words
            return named_first(word, [second, *rest].compact) if at_word?(word)
            return @args unless name_cmd?(word) && at_word?(second)

            name = name_of(second)
            name ? [word, name, *rest] : %w[usage]
          end

          def bare_mv?
            @words.size > 2 && @words.last == 'mv' && at_word?(@words.first)
          end

          def named_first(first, rest)
            name = name_of(first)
            name ? [NAMED, name, *rest] : %w[usage]
          end

          def at_word?(word) = word&.start_with?(AT) && word.length > 1

          def name_cmd?(word)
            FILTERS[word] == true || command_word?(word)
          end

          def command_word?(word)
            word == 'minion' || @commands.any? { _1.split.first == word }
          end

          def at?(word)
            at_word?(word) && !word.include?('*')
          end

          def new_args
            return @args if @args.size < 2

            name = target(@args[1])
            name ? [@args[0], name, *@args.drop(2)] : %w[usage]
          end

          def mv_args
            name = target(@args[1])
            name ? [@args[0], name] : %w[usage]
          end

          def target(word)
            return name_of(word) if at_word?(word)
            return word unless refused.include?(word)

            raise Refusal, "#{word} is a command, use @#{word}"
          end

          GRAMMAR = %w[solo fork dom color]

          def refused
            taken.reject { |word| word.match?(MINUS) } - GRAMMAR
          end

          def taken
            @taken ||= [
              *FILTERS.keys,
              *SETS.words,
              *COMMANDS.words,
              *@commands
            ]
          end
        end
      end
    end
  end
end
