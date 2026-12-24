require_relative '../silo/eli_check'
require_relative 'selection'

module Dude
  module Helpers
    class EliCommand
      SHAPES = [[]]

      def initialize(words, registry)
        @words = words
        @registry = registry
      end

      def call
        blocks = Selection.new(@words, @registry).blocks
        check = Dude::Silo::EliCheck.new(blocks, @registry.roster)
        puts check.lines
        exit 1 if check.failed?
      end
    end
  end
end
