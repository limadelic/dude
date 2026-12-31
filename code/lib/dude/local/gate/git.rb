module Dude
  module Local
    module Gate
      class Git
        PASSES = %w[
          add blame commit diff fetch grep log ls-files push rev-parse show
          status branch cat-file check-ignore ls-tree
        ]
        VALUED = %w[-C -c]

        def initialize(args)
          @args = args
        end

        def targets
          PASSES.include?(sub) ? [] : @args
        end

        private

        def sub(args = @args)
          word, *rest = args
          return word unless word&.start_with?('-')

          sub(VALUED.include?(word) ? rest.drop(1) : rest)
        end
      end
    end
  end
end
