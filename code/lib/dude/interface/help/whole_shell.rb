require 'delegate'

module Dude
  module Interface
    module Help
      class WholeShell < SimpleDelegator
        def print_table(list, **options)
          flush
          __getobj__.print_table(list, **options, truncate: false)
        end

        def say(*args)
          return @blank = true if args.empty?

          flush
          __getobj__.say(*args)
        end

        def flush
          __getobj__.say if @blank
          @blank = false
        end
      end
    end
  end
end
