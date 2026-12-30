require_relative '../../../../eli'

module Dude
  module Interface
    module Commands
      module Notes
        module Eli
          class Native
            DudeEli = Dude::Eli

            def initialize(word, eli = DudeEli)
              @word = word
              @eli = eli
            end

            def call = @eli.lint([@word])
          end
        end
      end
    end
  end
end
