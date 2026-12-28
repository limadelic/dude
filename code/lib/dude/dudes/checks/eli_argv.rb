require_relative '../../eli'
require_relative '../parentage'

module Dude
  module Dudes
    def self.eli_argv(...) = Checks.eli_argv(...)

    module Checks
      def self.eli_argv(...) = EliArgv.new(...)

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
