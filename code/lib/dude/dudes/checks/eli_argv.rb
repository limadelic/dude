require_relative '../../eli'
require_relative '../parentage'

module Dude
  module Dudes
    module Checks
      class EliArgv
        def initialize(roster)
          @parentage = Parentage.new(roster)
        end

        def call(name, path)
          Dude::Eli.argv(path, @parentage.local_word(name))
        end
      end
    end
  end
end
