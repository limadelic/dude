require_relative '../../eli'
require_relative '../../dudes/parentage'

module Dude
  module Local
    module Checks
      class EliArgv
        DudeEli = Dude::Eli
        Parentage = Dudes::Parentage

        def initialize(roster)
          @parentage = Parentage.new(roster)
        end

        def call(name, path)
          DudeEli.argv(path, @parentage.local_word(name))
        end
      end
    end
  end
end
