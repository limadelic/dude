require_relative '../../../linter'

module Dude
  module Helpers
    module Notes
      module Eli
        class Native
          def initialize(word, linter = Dude::Linter)
            @word = word
            @linter = linter
          end

          def call = @linter.run([@word])
        end
      end
    end
  end
end
