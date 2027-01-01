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
          PASSES.include?(sub) ? outputs : @args
        end

        private

        def outputs
          @args.each_index.filter_map { output_of(@args[_1], @args[_1 + 1]) }
        end

        def output_of(arg, file)
          return arg.delete_prefix('--output=') if arg.start_with?('--output=')

          file if arg == '--output'
        end

        def sub(args = @args)
          word, *rest = args
          return word unless word&.start_with?('-')

          sub(VALUED.include?(word) ? rest.drop(1) : rest)
        end
      end
    end
  end
end
