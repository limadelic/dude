module Dude
  module StatusLine
    module Spend
      def self.memory = MemoryCheckpoint

      class MemoryCheckpoint
        def initialize(data)
          @data = data
        end

        def read = @data
      end
    end
  end
end
