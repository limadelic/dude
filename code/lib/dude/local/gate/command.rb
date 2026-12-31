module Dude
  module Local
    module Gate
      class Command
        WRAPPERS = %w[command env exec nice nohup sudo time xargs]
        KEYWORDS = %w[if then else elif while until do ! {]
        OPTION_VALUE = /\A-[ugCnIPdLs]\z/
        ASSIGNMENT = /\A[A-Za-z_]\w*=/

        def initialize(words)
          @words = words
        end

        def call
          rest = @words.drop_while { |word| lead?(word) }
          return rest unless WRAPPERS.include?(File.basename(rest.first.to_s))

          Command.new(arguments(rest.drop(1))).call
        end

        private

        def lead?(word)
          ASSIGNMENT.match?(word) || KEYWORDS.include?(word)
        end

        def arguments(args)
          head = args.first.to_s
          return arguments(args.drop(2)) if OPTION_VALUE.match?(head)
          return arguments(args.drop(1)) if skipped?(head)

          args
        end

        def skipped?(word)
          word.start_with?('-') || ASSIGNMENT.match?(word)
        end
      end
    end
  end
end
