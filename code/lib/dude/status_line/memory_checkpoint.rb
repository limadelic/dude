module Dude
  module StatusLine
    class MemoryCheckpoint
      def initialize(data)
        @data = data
      end

      def read = @data
    end
  end
end
