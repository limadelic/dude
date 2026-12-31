module Dude
  module Local
    module Gate
      class Sort
        OUTPUT = /\A(?:-\w*o|--output)\z/
        ATTACHED = /\A(?:-\w*?o|--output=)(.+)\z/

        def initialize(args)
          @args = args
        end

        def targets
          @args.each_with_index.filter_map do |arg, index|
            arg[ATTACHED, 1] || (@args[index + 1] if arg.match?(OUTPUT))
          end
        end
      end
    end
  end
end
