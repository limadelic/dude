module Dude
  module Local
    module Gate
      class Copy
        FLAGS = %w[-t --target-directory]

        def initialize(args)
          @args = args
        end

        def targets
          dir = target_dir
          return @args.last(1) unless dir

          operands.reject { |arg| arg == dir }
            .map { |source| File.join(dir, File.basename(source)) }
        end

        private

        def target_dir
          index = @args.index { |arg| FLAGS.include?(arg) }
          return @args[index + 1] if index

          @args.filter_map { |arg| arg[/\A--target-directory=(.+)/, 1] }.first
        end

        def operands
          @args.reject { |arg| arg.start_with?('-') }
        end
      end
    end
  end
end
