module Dude
  module Helpers
    module Notes
      class EliNative
        def initialize(word)
          @word = word
        end

        def call
          require 'eli'
          ::Eli::CLI.new([@word]).run
        end
      end
    end
  end
end
