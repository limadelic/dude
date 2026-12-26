require 'delegate'

module Dude
  module Helpers
    class WholeShell < SimpleDelegator
      def print_table(list, **options)
        __getobj__.print_table(list, **options, truncate: false)
      end
    end
  end
end
