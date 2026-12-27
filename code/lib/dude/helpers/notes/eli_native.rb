require_relative '../../linter'

module Dude
  module Helpers
    module Notes
      class EliNative
        def initialize(word, linter = Dude::Linter)
          @word = word
          @linter = linter
        end

        def call = @linter.run([@word])
      end
    end
  end
end
