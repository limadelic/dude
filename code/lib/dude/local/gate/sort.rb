module Dude
  module Local
    module Gate
      class Sort
        OUTPUT = /\A(?:-\w*o|--output=?)/

        def initialize(args)
          @args = args
        end

        def targets
          return [] unless @args.grep(OUTPUT).any?

          @args.map { |arg| arg.sub(OUTPUT, '') }
        end
      end
    end
  end
end
