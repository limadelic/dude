require_relative '../../../eli'

module Dude
  module Helpers
    module Notes
      module Eli
        class Native
          def initialize(word, eli = Dude::Eli)
            @word = word
            @eli = eli
          end

          def call = @eli.lint([@word])
        end
      end
    end
  end
end
